{
  flake.nixosModules.anju-hardware = {
    lib,
    modulesPath,
    ...
  }: {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
    ];
    boot = {
      initrd.availableKernelModules = [
        "nvme"
        "xhci_pci"
        "ahci"
        "usb_storage"
        "sd_mod"
      ];
      kernelModules = [
        "kvm-intel"
      ];
    };
    fileSystems."/swimming-pool" = {
      device = lib.concatStringsSep ":" [
        "/dev/disk/by-partlabel/disk-main-bcachefs_ssd"
        "/dev/disk/by-id/ata-TOSHIBA_HDWG51GUZSVA_X5A2A04MFWRH"
        "/dev/disk/by-id/ata-TOSHIBA_MG08ACA16TE_61S0A0DPF57H"
      ];
      fsType = "bcachefs";
      options = [
        "noatime"
        "nofail"
        "x-systemd.device-timeout=30s"
        "x-systemd.requires=/dev/disk/by-id/ata-TOSHIBA_HDWG51GUZSVA_X5A2A04MFWRH"
        "x-systemd.requires=/dev/disk/by-id/ata-TOSHIBA_MG08ACA16TE_61S0A0DPF57H"
        "missing_dev_timeout=60"
      ];
    };
    environment.etc."machine-id".text = "80581d17707f4515805b37f268547c38\n";
    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  };
}
