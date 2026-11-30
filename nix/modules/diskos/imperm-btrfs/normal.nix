{self, ...}: {
  flake.nixosModules.imperm-btrfs = {
    imports = [self.nixosModules.imperm-btrfs-normal-shared];
    disko.devices.disk.main = {
      content = {
        partitions = {
          esp = {
            content = {
              format = "vfat";
              mountOptions = ["umask=0077"];
              mountpoint = "/boot";
              type = "filesystem";
            };
            name = "ESP";
            priority = 1;
            size = "5G";
            type = "EF00";
          };
          root = {
            content = {
              extraArgs = ["-f"];
              subvolumes = {
                "/@nix" = {
                  mountOptions = [
                    "subvol=@nix"
                    "compress=zstd"
                    "noatime"
                  ];
                  mountpoint = "/nix";
                };
                "/@persistent" = {
                  mountOptions = [
                    "subvol=@persistent"
                    "compress=zstd"
                    "noatime"
                  ];
                  mountpoint = "/persistent";
                };
                "/@snapshots" = {
                  mountOptions = ["subvol=@snapshots"];
                  mountpoint = "/snapshots";
                };
                "/@void" = {
                  mountOptions = [
                    "subvol=@void"
                    "compress=zstd"
                    "noatime"
                  ];
                  mountpoint = "/";
                };
                "/@void-blank" = {
                  mountOptions = ["subvol=@void-blank"];
                };
              };
              type = "btrfs";
            };
            name = "root";
            priority = 3;
            size = "100%";
          };
        };
        type = "gpt";
      };
      type = "disk";
    };
  };
}
