{lib, config, ...}: {
  options.users.kani-users = {
    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = ''
        Users managed externally via Kanidm. These are filtered out in the userborn module so the attributes exist
        and assertions (such as for home-manager) still hold, but the users aren't actually added to /etc/shadow and so on.
      '';
    };
  };
  config = {
    assertions = [
      {
        assertion = (config.users.kani-users.users != [] -> config.services.userborn.enable == false);
        message = "Userborn must be enabled for kani-users to take effect";
      }
    ];
  };
}