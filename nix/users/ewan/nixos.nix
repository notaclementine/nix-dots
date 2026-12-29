{self, ...}: {
  flake.nixosModules.ewan = {pkgs, ...}: {
    imports = with self.nixosModules; [
      ewan-preservation
      oledppuccin
      self.secretModules.ewan
    ];
    hjem = {
      users.ewan = {
        imports = with self.hjemNixosModules; [ewan];
        enable = true;
        directory = "/home/ewan";
        user = "ewan";
      };
    };
    programs.ydotool.enable = true;
    services.udev.packages = [
      (pkgs.writeTextFile {
        name = "yunzii-al80-udev-rules";
        destination = "/etc/udev/rules.d/70-yunzii-al80.rules";
        text = ''
          KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="28e9", ATTRS{idProduct}=="30af", TAG+="uaccess"
        '';
      })
    ];
    users = {
      groups.ewan = {
        gid = 2000;
      };
      users.ewan = {
        description = "Ewan Alecks";
        extraGroups = [
          "dialout"
          "la-famille"
          "rafware"
          "uucp"
          "wheel"
          "ydotool"
        ];
        group = "ewan";
        isNormalUser = true;
        linger = true;
        shell = pkgs.fish;
        uid = 2000;
      };
    };
  };
}
