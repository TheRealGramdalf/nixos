{
  imports = [
    # Commonly used config
    ../../common/zfs-boot.nix
    ../../common/systemd-boot.nix
    ../../common/treewide-defaults.nix
    ../../common/tomeutils.nix
    ../../common/nh.nix
    ../../common/posix-client.nix
    ../../common/ntfs.nix
    ../../common/apfs.nix
    ../../common/iphone.nix
    ../../common/msfonts.nix
    ../../common/hyperlegible.nix
    ../../common/kde.nix
    ../../common/backdoor.nix
    # Should be renamed to graphical
    ../../common/laptop.nix

    # Host-specific config
    ./hardware.nix
    ./configuration.nix
    ./users.nix
  ];
  time.timeZone = "America/Vancouver";
  system.stateVersion = "27.05";
  i18n.defaultLocale = "en_US.UTF-8";
  nixpkgs.hostPlatform = "x86_64-linux";
  nixpkgs.config = {
    allowUnfree = true;
    permittedInsecurePackages = [
    ];
  };
  networking = {
    hostName = "isthmus";
    hostId = "d1e593b0";
  };
}
