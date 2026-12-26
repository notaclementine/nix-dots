{
  flake.nixosModules.lena-hardware = {
    lib,
    modulesPath,
    ...
  }: {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
    ];

    pour-moi.ephemeralRoot = {
      device = "/dev/mapper/cryptlenix";
      afterUnits = ["cryptsetup.target"];
    };

    boot = {
      extraModulePackages = [];
      initrd = {
        availableKernelModules = ["uas"];
        kernelModules = [];
        luks.devices."cryptlenix".device = "/dev/disk/by-uuid/6a31662c-38a3-43f7-bf31-2185d0baf64d";
      };
      kernelModules = [];
    };

    fileSystems = {
      "/" = {
        options = ["subvol=@void" "compress=zstd" "noatime"];
        device = "/dev/disk/by-uuid/31955c6c-b21a-48f1-aa60-b2e9ac155e28";
        fsType = "btrfs";
      };
      "/boot" = {
        options = ["fmask=0077" "dmask=0077"];
        device = "/dev/disk/by-uuid/33D3-16FC";
        fsType = "vfat";
      };
      "/nix" = {
        options = ["subvol=@nix" "compress=zstd" "noatime"];
        device = "/dev/disk/by-uuid/31955c6c-b21a-48f1-aa60-b2e9ac155e28";
        fsType = "btrfs";
      };
      "/persistent" = {
        options = ["subvol=@persistent" "compress=zstd" "noatime"];
        device = "/dev/disk/by-uuid/31955c6c-b21a-48f1-aa60-b2e9ac155e28";
        fsType = "btrfs";
      };
      "/snapshots" = {
        options = ["subvol=@snapshots"];
        device = "/dev/disk/by-uuid/31955c6c-b21a-48f1-aa60-b2e9ac155e28";
        fsType = "btrfs";
      };
      "/swap" = {
        options = ["subvol=@swap" "noatime"];
        device = "/dev/disk/by-uuid/31955c6c-b21a-48f1-aa60-b2e9ac155e28";
        fsType = "btrfs";
      };
    };

    environment.etc."machine-id".text = "6bba83dbc7c44c879acc6a15582d5e30\n";
    nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
    swapDevices = [{device = "/swap/swapfile";}];
  };
}
