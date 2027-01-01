# UEFI only GPT
let
  hostname = "isthmus"; # Used to name drives & pools
  device = "disk/by-id/wwn-0x5002538d424542af"; # Path of the device relative to `/dev/`. Usually `disk/by-id/...`
in {
  disko.devices = {
    disk."zdisk" = {
      device = "/dev/${device}";
      type = "disk";
      content = {
        type = "gpt";
        partitions = {
          "${hostname}-zroot" = {
            label = "${hostname}-zroot";
            end = "-2G"; # Negative end means "Leave this much empty space at the end of the device"
            content = {
              type = "zfs";
              pool = "${hostname}-zroot";
            };
          };
          "${hostname}-zboot" = {
            label = "${hostname}-zboot";
            size = "100%";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
            };
          };
        };
      };
    };
    # https://docs.high-availability.com/ZFS-Tuning-Guide/#access-time-atimeonoff
    zpool."${hostname}-zroot" = {
      type = "zpool";
      options.ashift = "12";
      rootFsOptions = {
        # These are inherited to all child datasets as the default value
        canmount = "off"; # ...Except for `canmount`
        mountpoint = "none"; # Don't mount the main pool anywhere
        atime = "off"; # atime generally sucks, only enable it when needed
        compression = "zstd"; # Slightly more CPU heavy, but better compressratio
        xattr = "sa"; # Store extra attributes with metadata, good for performance
        acltype = "posix"; # Allows extra attributes i.e. SELinux
        dnodesize = "auto"; # Requires a feature (ZFS 0.8.4+), but sizes metadata nodes more efficiently
        normalization = "formD"; # Validate and normalize file names, good for SMB
        longname = "on";
      };

      datasets = {
        "ephemeral" = {
          type = "zfs_fs";
          options = {
            canmount = "noauto";
            mountpoint = "legacy";
          };
        };
        "ephemeral/nix" = {
          type = "zfs_fs";
          mountpoint = "/nix";
          options = {
            atime = "off";
            canmount = "noauto";
            mountpoint = "legacy";
          };
        };
        "ephemeral/nix/build" = {
          type = "zfs_fs";
          options = {
            sync = "disabled"; # this should be safe since build products are copied out when completed, and incomplete builds are discarded
            mountpoint = "/nix/var/nix/build"; # Not needed for initial boot
          };
        };
        "safe" = {
          type = "zfs_fs";
          options = {
            canmount = "noauto";
            mountpoint = "legacy";
          };
        };
        "safe/persist" = {
          type = "zfs_fs";
          mountpoint = "/persist";
          options = {
            canmount = "noauto";
            mountpoint = "legacy";
          };
        };
        "safe/home" = {
          type = "zfs_fs";
          mountpoint = "/home";
          options = {
            canmount = "noauto";
            mountpoint = "legacy";
          };
        };
        "system-state" = {
          type = "zfs_fs";
          mountpoint = "/";
          options = {
            canmount = "noauto";
            mountpoint = "legacy";
          };
        };
      };
      postCreateHook = ''
        zfs snapshot -r ${hostname}-zroot@blank
        zpool upgrade ${hostname}-zroot
      '';
    };
  };
}
