{
  networking.networkmanager.wifi.powersave = true;
  boot.kernelParams = [
    # Keep 3GB of RAM free at all times. Helps to prevent OOM when running
    # multiple memory-hungry programs (looking at you, webkit)
    "zfs.zfs_arc_sys_free=3221225472" # 3GiB
  ];
}
