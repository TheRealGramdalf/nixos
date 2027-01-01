{
  boot.initrd.availableKernelModules = ["xhci_pci" "ahci" "usbhid" "uas" "sd_mod"];
  boot.kernelModules = ["kvm-intel"];
  boot.loader.efi.canTouchEfiVariables = true;

  fileSystems."/" = {
    device = "isthmus-zroot/system-state";
    fsType = "zfs";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-partlabel/isthmus-zboot";
    fsType = "vfat";
    options = ["fmask=0022" "dmask=0022"];
  };

  fileSystems."/home" = {
    device = "isthmus-zroot/safe/home";
    fsType = "zfs";
  };

  fileSystems."/nix" = {
    device = "isthmus-zroot/ephemeral/nix";
    fsType = "zfs";
  };

  fileSystems."/persist" = {
    device = "isthmus-zroot/safe/persist";
    fsType = "zfs";
  };

  hardware.cpu.intel.updateMicrocode = true;
  hardware.bluetooth.enable = true;
}
