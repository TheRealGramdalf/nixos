{pkgs, ...}: {
  imports = [
    ./docker.nix
    ./networking.nix
    ./hardware.nix
    ./ssh.nix
    ../../common/tomeutils.nix
    ../../common/treewide-defaults.nix
    ../../common/systemd-boot.nix
    ./system.nix

    # Services
    ./services/services.nix
  ];
  boot.kernelPackages = pkgs.linuxPackages_6_18;
  boot.zfs.package = pkgs.zfs_2_4;
  time.timeZone = "America/Vancouver";
  nixpkgs.hostPlatform = "x86_64-linux";
  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "24.05";
  networking = {
    hostName = "aer";
    hostId = "943c5a42";
    fqdn = "aer.dedyn.io";
  };

  environment.systemPackages = with pkgs; [
    git
    sysz
    neovim
    tmux # Detached shell sessions
    smartmontools # SMART monitoring for block devices
    rsgain # replaygain 2.0 tagger
  ];
}
