{inputs, config, ...}: {
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    startAsUserService = true;
    extraSpecialArgs = {inherit inputs;};
    sharedModules = [
      ../../mods/home/main.nix
    ];
    users."cbe7b78d-c5ac-48cc-9615-b8117b4d4b77" = import ../../users/gramdalf/main.nix;
  };
  users.users."cbe7b78d-c5ac-48cc-9615-b8117b4d4b77" = {
    isNormalUser = true;
    group = "nogroup";
    home = "/home/cbe7b78d-c5ac-48cc-9615-b8117b4d4b77";
  };

  services.userborn.enable = true;
  users = {
    mutableUsers = false;
  };
  tome.kani-users = {
    enable = true;
    login.group = "c0730ec7-6d22-4744-ad68-19154d4b5125";
    wheel.group = "f5cc4b65-5850-468c-b3ae-1ba982b8a704";
    users = [
      "cbe7b78d-c5ac-48cc-9615-b8117b4d4b77" # gramdalf
    ];
  };

  environment.etc = {
    "profiles/per-user/gramdalf@auth.aer.dedyn.io" = {
      source = config.environment.etc."profiles/per-user/cbe7b78d-c5ac-48cc-9615-b8117b4d4b77".source;
    };
  };
}
