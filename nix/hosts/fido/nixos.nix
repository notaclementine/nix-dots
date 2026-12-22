{
  moduleWithSystem,
  not-nix,
  self,
  ...
}: {
  flake.nixosModules.fido-config = moduleWithSystem (
    {self', ...}: {
      config,
      lib,
      modulesPath,
      ...
    }: {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
        self.nixosModules.disko-mobile-luks
      ];
      boot = {
        initrd.systemd.services = {
          bootvine.enable = false;
          systemd-hibernate-resume.serviceConfig = {
            ExecStartPre = lib.mkForce null;
            ExecStopPost = lib.mkForce null;
          };
        };
        loader = {
          systemd-boot.enable = lib.mkForce false;
          limine = {
            resolution = "1080x2280x32";
            style = {
              graphicalTerminal.font.scale = "3x3";
              interface.resolution = "1080x2280";
            };
          };
        };
      };
      environment = {
        etc."machine-id".text = "4d496f629fb84b19b5bb165a1ad52469\n";
        systemPackages = [self'.packages.nvim-qwerty];
      };
      vanilla-mobile = {
        device.oneplus-enchilada.enable = true;
        cache.enable = false;
      };
      nixpkgs = {
        config.allowUnfreePackages = [
          "oneplus-sdm845-firmware"
        ];
        hostPlatform = lib.mkDefault "aarch64-linux";
      };
      networking.hostName = "fido";
      nix.settings = {
        cores = 4;
        http-connections = 30;
        max-jobs = 1;
        secret-key-files = [config.security.nix-secrets.secrets."nix-cache-key".path];
      };
      programs = {
        iio-hyprland.enable = true;
        nh.flake = "/persistent/dotfiles";
        steam.enable = false;
      };
      security.nix-secrets = {
        identityPaths = [
          "/persistent/nix-keys/age-identity.txt"
          "/persistent/nix-keys/yubikey-age.txt"
        ];
        storagePath = "/persistent/secrets";
      };
      services = {
        # skip login
        greetd.settings.initial_session = {
          command = "uwsm start default";
          user = "clementine";
        };
        udev.extraRules = ''
          SUBSYSTEM=="input", KERNEL=="event*", ATTRS{name}=="Alert slider", GROUP="clementine", MODE="0640", SYMLINK+="input/alert-slider"
        '';
        # ssh over usb
        usb-moded.settings.usbmode.mode = "developer_mode";
      };
      systemd.services.bootvine.enable = false;
      systemd = {
        /*
        # uh gotta double check this is right
        network.networks."30-wwan" = {
          matchConfig.Name = "rmnet_ipa0 qmapmux*";
          # mobileNetworkConfig.APN = "";
          networkConfig = {
            IPv6AcceptRA = false;
            LinkLocalAddressing = "no";
            LLDP = false;
          };
          linkConfig.RequiredForOnline = "no";
        };
        */
        /*
        tmpfiles.rules = [
          "L+ /var/lib/iwd/eduroam.8021x - - - - ${
            config.security.nix-secrets.secrets."clementine/wifi/eduroam".path
          }"
        ];
        */
      };
      networking.firewall.trustedInterfaces = ["usb0"];
      services.flatpak.enable = lib.mkForce false;
      time.timeZone = "Europe/Amsterdam";
      users = {
        mutableUsers = false;
        users.clementine.hashedPasswordFile = config.security.nix-secrets.secrets."clementine/linux".path;
      };

      # for when usb is absolutely needed, disables charging support
      specialisation.usb-host.configuration = {
        system.nixos.tags = ["usb-host"];
        vanilla-mobile.usb-gadget.enable = false;

        boot.kernelPackages = lib.mkOverride 40 (
          config.vanilla-mobile.installer.crossPkgs.linuxPackagesFor (
            config.vanilla-mobile.installer.vanillaMobileCrossPkgs.linuxKernels.linux_sdm845.override {
              kernelPatches = [
                {
                  name = "smbx-otg";
                  patch = not-nix "patches/smbx-otg.patch";
                }
              ];
            }
          )
        );

        hardware.deviceTree = {
          enable = true;
          overlays = [
            {
              name = "usb-host";
              dtsText = ''
                /dts-v1/;
                /plugin/;
                / {
                  compatible = "oneplus,enchilada";
                  fragment@0 {
                    target-path = "/soc@0/usb@a6f8800/usb@a600000";
                    __overlay__ { dr_mode = "host"; };
                  };
                };
              '';
            }
          ];
        };
      };
    }
  );
}
