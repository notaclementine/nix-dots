{self, ...}: {
  flake.nixosModules.anju-disko = {lib, ...}: {
    imports = [
      self.nixosModules.disko-gpt-plain
    ];

    boot.supportedFilesystems = ["bcachefs"];

    disko.devices.disk.main = {
      device = "/dev/disk/by-id/nvme-512GB_SSD_CN276BH4010366";
      content.partitions = {
        root.size = lib.mkForce "250G";
        swap = {
          name = "swap";
          priority = 2;
          size = "16G";
          content.type = "swap";
        };
        bcachefs_ssd = {
          name = "bcachefs_ssd";
          priority = 4;
          size = "100%";
        };
      };
    };
  };
}
