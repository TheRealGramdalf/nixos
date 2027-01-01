{
  inputs,
  ...
}: {
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {inherit inputs;};
    sharedModules = [
      ../../mods/home/main.nix
    ];
    users."gramdalf@auth.aer.dedyn.io" = import ../../users/gramdalf/main.nix;
  };
  users.users."gramdalf@auth.aer.dedyn.io" = {
    isNormalUser = true;
    group = "nogroup";
    home = "/home/gramdalf@auth.aer.dedyn.io";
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
      "gramdalf@auth.aer.dedyn.io"
    ];
  };
}
