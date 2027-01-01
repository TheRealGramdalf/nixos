{

  boot.initrd.availableKernelModules = [ "xhci_pci" "ahci" "usbhid" "uas" "sd_mod" ];
  boot.kernelModules = [ "kvm-intel" ];



  hardware.cpu.intel.updateMicrocode = true;
  hardware.bluetooth.enable = true;
}