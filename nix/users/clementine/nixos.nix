{self, ...}: {
  flake.nixosModules = {
    clementine-graphical = {pkgs, ...}: {
      imports = with self; [
        commonModules.clementine-graphical
        nixosModules.clementine-headless
        secretModules.clementine-graphical
      ];
      hjem.users.clementine.imports = [self.hjemNixosModules.clementine-graphical];
      services = {
        pcscd.enable = true;
        udev = {
          /*
          first 3 rules are for the fiio dac
          */
          extraRules = ''
            KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="2972", ATTRS{idProduct}=="0104", MODE="0600", OWNER="clementine"
            KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="0666", ATTRS{idProduct}=="0888", MODE="0600", OWNER="clementine"
            SUBSYSTEM=="usb", ATTR{idVendor}=="0666", ATTR{idProduct}=="0888", MODE="0600", OWNER="clementine"
          '';
          packages = with pkgs; [
            yubikey-personalization
          ];
        };
      };
    };
    clementine-headless = {
      imports = with self; [
        commonModules.clementine-headless
        nixosModules.clementine-preservation
        nixosModules.oledppuccin
        secretModules.clementine-headless
      ];
      hjem.users.clementine = {
        imports = [self.hjemNixosModules.clementine-headless];
        directory = "/home/clementine";
      };
      users = {
        groups.clementine = {
          gid = 2026;
        };

        users.clementine = {
          extraGroups = [
            "dialout"
            "input"
            "la-famille"
            "rafware"
            "uucp"
            "wheel"
          ];
          group = "clementine";
          isNormalUser = true;
          linger = true;
          uid = 2026;
        };
      };
    };
  };
}
