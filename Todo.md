? ~~reset gidnumber for unix accounts~~ (Groups not done yet, )
Figure out netbird multiple accounts - OIDC sync only possible with cloud version at the moment, manual invite may require mail server
Add modals to network shares on dashy
~~Add default perms for paperless-ngx~~
Copy ripped CDs to the server
Fix ARM movie/tv show encoding
Fix perms in SMB share folders + inheritance configs
Add welcome document explaining the server
Add idrac metrics with `node_exporter`
Investigate ebpf metrics for zpool latency (https://github.com/cloudflare/ebpf_exporter)

Breakpoint hook:
https://unix.stackexchange.com/a/728663
https://nixos.org/manual/nixos/stable/#sec-replace-modules


Add release note links
- Vaultwarden https://github.com/dani-garcia/vaultwarden/releases
- Paperless https://github.com/paperless-ngx/paperless-ngx/releases
- Netbird https://github.com/netbirdio/netbird/releases
- Kanidm https://github.com/kanidm/kanidm/releases
- NixOS https://nixos.org/manual/nixos/stable/release-notes
- Traefik https://doc.traefik.io/traefik/migrate/v3/
- Grafana https://grafana.com/docs/grafana/latest/whatsnew/
- Grafana Alloy https://github.com/grafana/alloy/blob/main/CHANGELOG.md
- Grafana Loki https://grafana.com/docs/loki/latest/release-notes/ https://grafana.com/docs/loki/latest/setup/upgrade/
- ZFS https://github.com/openzfs/zfs/releases


https://cr0x.net/en/zfs-snapshot-deletion-wont-delete/
https://gist.github.com/lbrame/f9034b1a9fe4fc2d2835c5542acb170a#user-content-quick-version-apply-the-mitigations-i-am-personally-using
https://svennd.be/understanding-zfs-checksum/


udev: use `systemd-analyze cat-config udev/rules.d`
046d:c537 - g602 receiver
framework-tool-tui
https://github.com/FrameworkComputer/linux-docs/blob/main/misc/audio-diagnostic/readme.md
https://github.com/FrameworkComputer/linux-docs/blob/main/Enhanced-WiFi-Analyzer/README.md
https://github.com/FrameworkComputer/linux-docs/blob/main/log-helper/readme.md
https://github.com/FrameworkComputer/linux-docs/blob/main/Tuned-PPD-Customizer-Script/readme.md
https://github.com/FrameworkComputer/linux-docs/blob/main/usb-events/readme.md


- `hardware.inputmodule`
- `hardware.ksm?`
- `hardware.sensor.hddtemp.enable ?`
- `kexec?`
- `boot.loader.refind`
- `boot.zfs.forceImportRoot - zfs_force option`
- `fonts.enableDefaultPackages?`
- `fonts.fontconfig.hinting.enable`
- `fonts.fontconfig.subpixel.lcdfilter`
- `networking.networkmanager.dns`
- `nix.daemonCPUSchedPolicy`
- `nix.daemonIOSchedClass`
- `nix.daemonIOSchedPriority`
- `nix.optimise.automatic # With fast-nix-gc/optimise`
- `powerManagement.cpuFreqGovernor`
- `powerManagement.powertop.enable`
- `programs.appimage.enable`
- `programs.appimage.binfmt`
- `programs.arp-scan.enable`
- `programs.bash.undistractMe.enable`
- `programs.bat.enable`
- `programs.bcc.enable`
- `programs.chromium.extensions`
- `programs.comma.enable`
- `programs.command-not-found.enable`
- `programs.gamemode.enable?`
- `programs.localsend.enable`
- `programs.neovim.defaultEditor`
- `programs.neovim.viAlias`
- `programs.neovim.vimAlias`
- `programs.obs-studio.enable`
- `programs.system-config-printer.enable`
- `programs.trippy.enable`
- `programs.udevil.enable`
- `programs.vivid.enable`

# Diffing nixos configurations

- `nix eval .#nixosConfigurations.<name>.system.build.toplevel` - get drv path
- Make change, `nix eval` to get the second path
- `nix diff path1 path2`
- Profit

# Remote builds

Check whether you are a trusted user
- `nix build nixpkgs#hello --option substituters "https://nix-community.cachix.org"`

- You must define `i686-linux` as a system for 32bit builds (e.g. audacity SDL)
- `--max-jobs 0` forces remote builders to be used
- Set the `posix` group