{
  lib,
  config,
  ...
}: let cfg = config.tome.kani-users; in{
  options.tome.kani-users = {
    enable = lib.mkEnableOption "kanidm remote users, active directory style";
    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = ''
        Users managed externally via Kanidm. These are filtered out in the userborn module so the attributes exist
        and assertions (such as for home-manager) still hold, but the users aren't actually added to /etc/shadow and so on.
      '';
    };
    login = {
      group = lib.mkOption {
        type = lib.types.str;
        description = ''
          Primary `pam_allowed_login_groups` entry. Used for mapping extra groups
        '';
      };
      maps = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        description = ''
          Local groups to grant membership for remote users
        '';
        default =
          [
            "video"
          ]
          ++ lib.optional config.networking.networkmanager.enable "netdev";
      };
    };
    wheel = {
      group = lib.mkOption {
        type = lib.types.str;
        description = ''
          Wheel group used to grant sudo permissions (and other admin perms)
        '';
      };
      maps = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        description = ''
          Local groups to grant membership for remote wheel users
        '';
        default =
          [
            "wheel"
          ]
          ++ lib.optional (config.users.groups."trusted-users" or false) "trusted-users"
          ++ lib.optional config.programs.wireshark.enable "wireshark"
          ++ lib.optional config.virtualisation.docker.enable "docker";
      };
    };
  };
  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.tome.kani-users.users != [] -> config.services.userborn.enable == true;
        message = "Userborn must be enabled for kani-users to take effect";
      }
    ];
    warnings = [

    ];

    services.kanidm = {
    client.enable = true;
    unix = {
      enable = true;
      settings = {
        version = "2";
        default_shell = lib.getExe config.users.defaultUserShell;
        kanidm = {
          # In version 2, this is under `kanidm`
          pam_allowed_login_groups = [cfg.login.group];
          map_group = []
          ++ lib.map (g: 
          {
            local = g;
            "with" = cfg.login.group;
          }
          ) cfg.login.maps
          ++ lib.map (g: {
            local = g;
            "with" = cfg.wheel.group;
          }) cfg.wheel.maps
          ;
        };
      };
    };
  };
  };
}
