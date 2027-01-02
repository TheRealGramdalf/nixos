## What is it?

![alt text](your-update-murders-children.png)

Kani-users is an organic (no AI), home grown module which aims to provide a similar experience to Microsoft Entra ID (formerly Active Directory) and Microsoft Intune.

## Architecture

- Users are managed imperatively with a single source of truth, a [Kanidm](https://kanidm.com) server (Entra ID equivalent)
- The Kanidm [unix integration](https://kanidm.github.io/kanidm/stable/integrations/pam_and_nsswitch.html) is used to provide access to the users at runtime
- Home-manager is used to load user profiles (environment, programs, configuration, etc) via `users.users.<name>.packages` (MS Intune)
    - A number of hacks are needed to allow this to work. See below.

## Workarounds

In no particular order:

- `home-manager` expects users to be present in `users.users`, but NixOS adds such users to `/etc/{passwd,shadow,group}`. The `userborn` module simply needs an extra conditional to prevent external users from being added, which is implemented by vendoring the module in-tree:
```nix
(lib.filterAttrs (_: u: u.enable
    
# exclude if user is external
&& !(builtins.elem u.name config.tome.kani-users.users)

) config.users.users)
```
- NixOS imposes an arbitrary 32 character limit on usernames in `users.users`, which is an artefact of a time when `useradd` imposed this limit also. In recent times, `useradd` now uses the limit glibc has always used, which is 256 characters. This is also implemented by redefining the module in tree.
    - *note: I'm working on lifting this limit in nixpkgs*
    - *note: This may be off by one, I haven't checked glibc source code yet*
    - Links:
        - `apply` assertion introduced https://github.com/NixOS/nixpkgs/commit/1b0cb040d9e44910edf8496f517d42c3878e9af2
        - assertion edited for code correctness https://github.com/NixOS/nixpkgs/commit/1438803fb5b6797869f6663e8fb35f833607e53e
        - useradd 32 char limit discussion on the arch forums https://bbs.archlinux.org/viewtopic.php?id=251984
        - modern useradd name length limit https://www.man7.org/linux/man-pages/man8/useradd.8.html
        - userborn has no length limit https://github.com/nikstur/userborn/blob/ad1c98b0219706e03b3752f814df85bc6a347516/rust/userborn/src/config.rs#L20
```nix
{
  apply =                                                                                                
    x:                                                                                                   
    assert (                                                                                             
      stringLength x < 256 || abort "Username '${x}' is longer than 255 characters which is not allowed!"
    );                                                                                                   
    x;
}
```
- The option `home-manager.startAsUserService = true;` must be set to delay home activation until the user logs in. This ensures that the kanidm-unixd daemon is up and responding when activation runs, or the service will fail as it can't resolve the user directly after boot.
- When using the pretty name (`uid_attr_map`) in kanidm-unixd, home-manager resolves `$USER` to the SPN during activation instead of the UUID. This causes environment variables such as `$PATH` to interpolate `/etc/profiles/per-user/$USER` incorrectly, as profiles are created using the stable UUID instead. The current workaround is to:
```nix
{
    environment.etc = {
        "profiles/per-user/gramdalf@auth.aer.dedyn.io" = {
            source = config.environment.etc."profiles/per-user/cbe7b78d-c5ac-48cc-9615-b8117b4d4b77".source;
        };
    };
}
```
This hard-codes the username, which is not ideal. Alternative solutions are to set `uid_attr_map` to `uuid` (not great for end user visibility) or to patch the [activation script](https://github.com/nix-community/home-manager/blob/f5cb1ad9073e8f7e2535b81a7f47d4e5b0491806/modules/lib-bash/activation-init.sh#L138) to read a different value