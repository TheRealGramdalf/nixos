{config, ...}: {
  services.klipper = {
    enable = true;
    user = "moonraker";
    group = "moonraker";
    mutableConfig = true;
    configDir = "/persist/services/klipper/config";
    configFile = "/persist/services/klipper/config/printer.cfg";
    firmwares."anycubic-i3-mega" = {
      # Don't bother compiling this unless needed
      enable = true;
      serial = "/dev/serial/by-id/usb-Silicon_Labs_CP2102_USB_to_UART_Bridge_Controller_0001-if00-port0";
      enableKlipperFlash = true;
      configFile = ./firmware-config;
    };
  };
  services.mainsail = {
    enable = true;
    nginx = {
      locations = {
        "/webcam/snapshot" = {
          proxyPass = "http://127.0.0.1:8080/snapshot";
        };
         "/webcam/stream" = {
           proxyPass = "http://127.0.0.1:8080/stream";
         };
      };
      extraConfig = ''
        client_max_body_size 2G;
      '';
    };
  };
  networking.firewall = {
    allowedTCPPorts = [80 config.services.moonraker.port];
  };

  security.polkit.enable = true;
  services.moonraker = {
    enable = true;
    allowSystemControl = true;
    stateDir = "/persist/services/klipper";
    settings = {
      file_manager.enable_object_processing = true;
      server.max_upload_size = 2048;
      authorization = {
        trusted_clients = [
          "10.0.0.0/8"
          "127.0.0.0/8"
          "169.254.0.0/16"
          "172.16.0.0/12"
          "192.168.0.0/16"
          "FE80::/10"
          "::1/128"
        ];
        cors_domains = [
          "*://*.local"
          "*://*.lan"
          "*://${config.networking.hostName}"
        ];
      };
      # Required for orca-slicer to upload prints
      octoprint_compat = {};
    };
  };

  # Adapted from https://github.com/rcambrj/dotfiles/blob/489d3691fbf5e8d6beb9c8d643e15e5ac6f51608/hosts/elderberry/ustreamer.nix
  services.ustreamer = {
    enable = true;
    device = "/dev/v4l/by-id/usb-046d_Logi_Group_Camera_91CD0AE5-video-index0";
    # v4l2-ctl --dev /dev/v4l/by-id/usb-046d_Logi_Group_Camera_91CD0AE5-video-index0 --list-formats-ext
    extraArgs = [
      "--resolution=1920x1080"
      "--desired-fps=10"
      "--slowdown"
      "--tcp-nodelay"

      "--format=MJPEG"
      #"--encoder=HW" # Use pre-encoded MJPEG frames directly from camera hardware (?)
    ];
  };

  # Auto restart klipper when the printer is connected via usb
  # Credit https://github.com/Klipper3d/klipper/issues/835#issuecomment-441186301
  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTRS{idVendor}=="10c4", ATTRS{idProduct}=="ea60", ACTION=="add", RUN+="/bin/sh -c 'sleep 3 && systemctl restart klipper.service'"
  '';
}
