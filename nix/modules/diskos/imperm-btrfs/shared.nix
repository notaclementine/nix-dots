{
  inputs,
  self,
  ...
}: {
  flake.nixosModules.btrfs-ephemeral = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.pour-moi.ephemeralRoot;
  in {
    imports = [
      inputs.disko.nixosModules.disko
      self.nixosModules.preservation
    ];

    options.pour-moi.ephemeralRoot = {
      device = lib.mkOption {
        type = lib.types.str;
        description = "Block device containing the Btrfs @void subvolume.";
      };

      afterUnits = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "Systemd units that must finish before rolling back @void.";
      };

      btrfsContent = lib.mkOption {
        type = lib.types.attrs;
        readOnly = true;
        internal = true;
        default = {
          type = "btrfs";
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
        };
      };
    };

    config = {
      boot.initrd.systemd.services.rollback-void = {
        after = ["systemd-hibernate-resume.service"] ++ cfg.afterUnits;
        before = ["sysroot.mount"];
        description = "Roll back @void root subvolume to blank snapshot";
        path = [
          pkgs.btrfs-progs
          pkgs.coreutils
          pkgs.gawk
          pkgs.util-linux
        ];
        serviceConfig.Type = "oneshot";
        unitConfig.DefaultDependencies = "no";
        wantedBy = ["initrd.target"];
        script = ''
          mkdir -p /mnt
          mount ${lib.escapeShellArg cfg.device} /mnt
          for sub in $(btrfs subvolume list -o /mnt/@void 2>/dev/null | awk '{print $NF}' | sort -r); do
            btrfs subvolume delete "/mnt/$sub" || true
          done
          btrfs subvolume delete /mnt/@void
          btrfs subvolume snapshot /mnt/@void-blank /mnt/@void
          umount /mnt
        '';
      };

      fileSystems = {
        "/nix".neededForBoot = true;
        "/persistent".neededForBoot = true;
      };
    };
  };
}
