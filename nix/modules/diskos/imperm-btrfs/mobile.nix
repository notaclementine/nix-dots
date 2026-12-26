{self, ...}: {
  flake.nixosModules.disko-mobile-luks = {config, ...}: {
    imports = [self.nixosModules.btrfs-ephemeral];

    pour-moi.ephemeralRoot = {
      device = "/dev/mapper/bedrock";
      afterUnits = ["cryptsetup.target"];
    };

    disko.devices.disk = {
      boot = let
        label = "nixos-boot";
      in {
        type = "disk";
        device = "/dev/disk/by-label/${label}";
        imageName = label;
        # this is the limit of the phone itself I cant fit a bigger /boot
        imageSize = "2800M";
        content = {
          type = "filesystem";
          format = "vfat";
          mountpoint = "/boot";
          mountOptions = [
            # `/boot/loader/random-seed` shouldn't be world accessible.
            "umask=0077"
            # Continuous Discard/trim For SSDs.
            "discard"
          ];
          extraArgs = [
            "-n"
            label
            "-S"
            (toString config.vanilla-mobile.deviceInfo.imageSectorSize)
          ];
        };
      };

      root = let
        label = "nixos-root";
      in {
        type = "disk";
        device = "/dev/disk/by-label/${label}";
        imageName = label;
        # The size of the image that will be flashed. It will be expanded to the full
        # available space once booted into.
        imageSize = "9G";
        preCreateHook = ''
          printf '%s' '1234' >/tmp/nixos-root.key
        '';
        content = {
          type = "luks";
          name = "bedrock";
          settings = {
            # Enable discard/TRIM support. fstrim isn't needed, because `discard=async`
            # is the default on BTRFS.
            # There is some security tradeoff. See <https://wiki.archlinux.org/title/Dm-crypt/Specialties#Discard/TRIM_support_for_solid_state_drives_(SSD)>.
            allowDiscards = true;
            # Improve SSD performance.
            # See <https://wiki.archlinux.org/title/Dm-crypt/Specialties#Disable_workqueue_for_increased_solid_state_drive_(SSD)_performance>.
            bypassWorkqueues = true;
          };
          extraFormatArgs = [
            "--label"
            label
            "--sector-size"
            (toString config.vanilla-mobile.deviceInfo.imageSectorSize)
          ];
          # Just for initial encryption in the VM.
          passwordFile = "/tmp/nixos-root.key";
          content = config.pour-moi.ephemeralRoot.btrfsContent;
        };
      };
    };

    vanilla-mobile.disko.enable = true;

    boot = {
      consoleLogLevel = 2;
      kernelParams = ["quiet"];
      initrd = {
        systemd = {
          paths.systemd-ask-password-console.enable = false;
          services.systemd-ask-password-console.enable = false;
        };
        unl0kr = {
          enable = true;
          settings.general.backend = "drm";
        };
      };
    };
  };
}
