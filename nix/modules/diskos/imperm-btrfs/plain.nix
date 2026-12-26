{self, ...}: {
  flake.nixosModules.disko-gpt-plain = {config, ...}: {
    imports = [self.nixosModules.btrfs-ephemeral];

    pour-moi.ephemeralRoot = {
      device = "/dev/disk/by-partlabel/disk-main-root";
      afterUnits = ["dev-disk-by\\x2dpartlabel-disk\\x2dmain\\x2droot.device"];
    };

    disko.devices.disk.main = {
      type = "disk";
      content = {
        type = "gpt";
        partitions = {
          esp = {
            name = "ESP";
            priority = 1;
            size = "5G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = ["umask=0077"];
            };
          };
          root = {
            name = "root";
            priority = 3;
            size = "100%";
            content = config.pour-moi.ephemeralRoot.btrfsContent;
          };
        };
      };
    };
  };
}
