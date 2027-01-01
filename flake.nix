{
  description = "TheRealGramdalf's no-longer-experimental config";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager-stable = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpkgs-patcher = {
      url = "github:gepbird/nixpkgs-patcher";
    };

    openwrt-imagebuilder = {
      url = "github:astro/nix-openwrt-imagebuilder";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-minecraft = {
      url = "github:Infinidoge/nix-minecraft";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    anyrun = {
      url = "github:anyrun-org/anyrun";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mindwtr = {
      url = "github:therealgramdalf/mindwtr-flake";
      #url = "git+file:///home/gramdalf/Documents/mindwtr-flake";
      # Bun update borked bun2nix
      #inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    minegrub-theme = {
      url = "github:Lxtharia/minegrub-world-sel-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpkgs-patch-esphome-fhs-env = {
      url = "https://github.com/NixOS/nixpkgs/commit/6e6f969d403e39ad3d6e133041adc2da7e0f07be.diff";
      flake = false;
    };

    nixpkgs-patch-freecad-update = {
      url = "https://github.com/NixOS/nixpkgs/commit/02eb2dc07894ccc74a8e71af318ed218d365e46b.diff";
      flake = false;
    };
  };

  outputs = inputs @ {
    nixpkgs,
    nixpkgs-stable,
    home-manager,
    nixos-hardware,
    ...
  }:
  # Create convenience shorthands
  let
    stableNixosSystem = nixpkgs-stable.lib.nixosSystem;
    patchedNixosSystem = inputs.nixpkgs-patcher.lib.nixosSystem;
    inherit (nixpkgs.lib) nixosSystem;
    tome = import ./lib/main.nix inputs.nixpkgs.lib;
    x86pkgs = nixpkgs.legacyPackages.x86_64-linux;
  in {
    # To run checks on a host (i.e. `nix why-depends <host> nixpkgs#hello`), use .#nixosConfigurations.HOSTNAME.config.system.build.toplevel
    ## Dev stuff
    formatter.x86_64-linux = x86pkgs.alejandra;
    devShells.x86_64-linux = {
      "default" = x86pkgs.mkShellNoCC {
        name = "hecker";
        meta.description = "The default development shell for my NixOS configurations";
        # Enable flakes/nix3 for convenience
        NIX_CONFIG = "extra-experimental-features = nix-command flakes";
        # packages available in the dev shell
        packages = with x86pkgs; [
          alejandra # nix formatter
          git # flakes require git, and so do I
          statix # lints and suggestions
          deadnix # clean up unused nix code
          disko # Declarative disk partitioning, easier than `nix run`
          just
        ];
      };
      "klipperwrt" = x86pkgs.mkShellNoCC {
        name = "klipperwrt-firmware";
        meta.description = "Devshell with the necessary packages to build klipper firmware";
        # Instructions:
        # - Mount the SDCard from the wifi box
        # - Use `sudo -i` to become root
        # - As root, enter the shell
        # - CD to the klipper repo (upper/root/klipper)
        # - Run `make clean` to clean caches
        # - Run `make` to build the firmware
        # - Run `make flash FLASH_DEVICE=/dev/serial/by-id/<serial-id>` to flash the firmware directly
        # packages available in the dev shell
        packages = with x86pkgs; [
          python3
          pkgsCross.avr.stdenv.cc
          gcc-arm-embedded
          bintools-unwrapped
          libffi
          libusb1
          avrdude
          stm32flash
          #wxGTK32 # For bossac, whatever that is
        ];
      };
      "tasmota" = x86pkgs.mkShell {
        packages = with x86pkgs; [
          esptool
          #espflash
          #uclibc
          #zopfli
          platformio
          platformio-core
          python312
          python312Packages.pip
          python312Packages.zopfli
          python312Packages.wheel
        ];
      };
    };
    nixosConfigurations = {
      "ripjaw" = nixosSystem {
        specialArgs = {
          inherit inputs;
          stability = "unstable";
        };
        modules = [
          ./hosts/ripjaw/main.nix
          ./mods/nixos/main.nix
          home-manager.nixosModules.home-manager
        ];
      };
      "aerwiar" = patchedNixosSystem {
        specialArgs = {
          inherit inputs;
          stability = "unstable";
        };
        nixpkgsPatcher.inputs = inputs;
        modules = [
          nixos-hardware.nixosModules.framework-16-7040-amd
          ./hosts/aerwiar/main.nix
          ./mods/nixos/main.nix
          home-manager.nixosModules.home-manager
        ];
      };
      "muffin-time" = stableNixosSystem {
        specialArgs = {
          inherit inputs;
          stability = "stable";
        };
        modules = [
          nixos-hardware.nixosModules.lenovo-thinkpad-t14-amd-gen1
          ./hosts/muffin-time/main.nix
        ];
      };
      "atreus" = nixosSystem {
        specialArgs = {stability = "unstable";};
        modules = [
          nixos-hardware.nixosModules.framework-16-7040-amd
          ./hosts/atreus/main.nix
          ./mods/nixos/main.nix
          home-manager.nixosModules.home-manager
        ];
      };
      "aer" = patchedNixosSystem {
        specialArgs = {
          inherit inputs;
          inherit tome;
          stability = "unstable";
        };
        nixpkgsPatcher.inputs = inputs;
        modules = [
          ./hosts/aer/main.nix
          ./mods/nixos/main.nix
        ];
      };
      "klippy" = nixosSystem {
        specialArgs = {
          inherit inputs;
          inherit tome;
          stability = "unstable";
        };
        modules = [
          ./hosts/klippy/main.nix
        ];
      };
      "orthanc" = nixosSystem {
        specialArgs = {
          inherit inputs;
          stability = "unstable";
        };
        modules = [
          ./hosts/orthanc/main.nix
          ./mods/nixos/main.nix
        ];
      };
      "isthmus" = nixosSystem {
        specialArgs = {
          inherit inputs;
          stability = "unstable";
        };
        modules = [
          ./hosts/isthmus
          ./mods/nixos/main.nix
          home-manager.nixosModules.home-manager
        ];
      };
      "iso" = nixosSystem {
        system = "x86_64-linux";
        specialArgs = {stability = "unstable";};
        modules = [
          ./common/tomeutils.nix
          ./common/treewide-defaults.nix
          ({modulesPath, ...}: {
            imports = [
              "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix"
            ];
            users.users."root".openssh.authorizedKeys.keys = [
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL5ibKzd+V2eR1vmvBAfSWcZmPB8zUYFMAN3FS6xY9ma"
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKkR0w0kYy8ad6ulnF9o7ULZXOMy7kOdoxXzTEi5dqcq"
            ];
            services.openssh.openFirewall = true;
          })
        ];
      };
      "guiso" = nixosSystem {
        specialArgs = {
          inherit inputs;
          inherit tome;
          stability = "unstable";
        };
        modules = [
          ./hosts/guiso/main.nix
        ];
      };
    };
    packages.x86_64-linux = let
      pkgs = x86pkgs;
    in {
      filedialpy = pkgs.python3Packages.callPackage ./pkgs/filedialpy.nix {};
      timekpr-webui = pkgs.python3Packages.callPackage ./pkgs/timekpr-webui.nix {python = pkgs.python313;};
      # Must be built with --option sandbox false at the moment due to platformio fetching dependencies
      #tasmota = pkgs.callPackage ./pkgs/tasmota.nix {};
      tasmota-ssl = pkgs.callPackage ./pkgs/tasmota.nix {
        userConfig = builtins.readFile ./hosts/smarthome/tasmota-tls.h;
      };
      tasmota-kuled = pkgs.callPackage ./pkgs/tasmota.nix {
        userConfig = builtins.readFile ./hosts/smarthome/kuled.h;
      };
      peetscastle = pkgs.callPackage ./hosts/peetscastle/main.nix {
        inherit inputs;
        inherit pkgs;
      };
      killridge = pkgs.callPackage ./hosts/killridge/main.nix {
        inherit inputs;
        inherit pkgs;
      };
      klipperwrt = pkgs.callPackage ./hosts/klipperwrt/main.nix {
        inherit inputs;
        inherit pkgs;
      };
    };
  };
}
