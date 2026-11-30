{
  inputs,
  self,
  ...
}: {
  flake.nixosModules = {
    imperm-btrfs-shared = {pkgs, ...}: {
      imports = [
        inputs.disko.nixosModules.disko
        self.nixosModules.preservation
      ];
      boot.initrd.systemd.services.rollback-void = {
        after = ["systemd-hibernate-resume.service"];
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
      };
      fileSystems = {
        "/nix".neededForBoot = true;
        "/persistent".neededForBoot = true;
      };
    };
    imperm-btrfs-luks-shared = {
      imports = [self.nixosModules.imperm-btrfs-shared];
      boot.initrd.systemd.services.rollback-void = {
        after = ["cryptsetup.target"];
        script = ''
          mkdir -p /mnt
          mount /dev/mapper/bedrock /mnt
          for sub in $(btrfs subvolume list -o /mnt/@void 2>/dev/null | awk '{print $NF}' | sort -r); do
            btrfs subvolume delete "/mnt/$sub" || true
          done
          btrfs subvolume delete /mnt/@void
          btrfs subvolume snapshot /mnt/@void-blank /mnt/@void
          umount /mnt
        '';
      };
    };
    imperm-btrfs-normal-shared = {
      imports = [self.nixosModules.imperm-btrfs-shared];
      boot.initrd.systemd.services.rollback-void = {
        after = ["dev-disk-by\\x2dpartlabel-disk\\x2dmain\\x2droot.device"];
        script = ''
          mkdir -p /mnt
          mount /dev/disk/by-partlabel/disk-main-root /mnt
          for sub in $(btrfs subvolume list -o /mnt/@void 2>/dev/null | awk '{print $NF}' | sort -r); do
            btrfs subvolume delete "/mnt/$sub" || true
          done
          btrfs subvolume delete /mnt/@void
          btrfs subvolume snapshot /mnt/@void-blank /mnt/@void
          umount /mnt
        '';
      };
    };
  };
}
