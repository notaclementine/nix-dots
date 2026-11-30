{
  inputs,
  self,
  ...
}: {
  flake.nixosModules = {
    portable = {pkgs, ...}: {
      imports = with self.nixosModules; [
        graphical
        wireless
      ];
      environment.systemPackages = with pkgs; [
        brightnessctl
        jolt-tui
      ];
      hardware.bluetooth.enable = true;
      powerManagement.enable = true;
      system.nixos-core.persistence.stores."/persistent".directories = [
        "/var/lib/bluetooth"
      ];
      services = {
        #power-profiles-daemon.enable = true;
        upower.enable = true;
      };
      systemd.targets = {
        sleep.enable = false;
        suspend.enable = false;
      };
    };

    laptops = {lib, ...}: {
      imports = [self.nixosModules.portable];
      services.logind.settings.Login.HandleLidSwitch = lib.mkDefault "suspend-then-hibernate";
    };

    mobile = {lib, ...}: {
      imports = [
        inputs.mobile.nixosModules.vanilla-mobile
        self.nixosModules.portable
      ];
      boot = {
        kexec.enable = false;
        loader = {
          efi.canTouchEfiVariables = lib.mkForce false;
          limine.efiInstallAsRemovable = true;
        };
      };
      system.nixos-core.persistence.stores."/persistent".directories = [
        "/var/cache/swclock-offset"
      ];
      systemd = {
        user.services.usb-moded-notify.enable = lib.mkForce false;
        services = {
          hexagonrpcd-sdsp.serviceConfig = {
            StandardOutput = "null";
            StandardError = "null";
          };
          rmtfs.before = [
            "iwd.service"
            "systemd-networkd.service"
          ];
          swclock-offset-boot.after = ["local-fs.target"];
        };
      };
      vanilla-mobile.powerManagement = {
        enable = false;
        sleepInhibitors.enableDefault = false;
      };
    };
  };
}
