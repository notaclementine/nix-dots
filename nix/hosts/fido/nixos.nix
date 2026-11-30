{
  moduleWithSystem,
  self,
  ...
}: {
  flake.nixosModules.fido-config = moduleWithSystem (
    {self', ...}: {
      config,
      lib,
      modulesPath,
      ...
    }: {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
        self.nixosModules.imperm-btrfs-luks-mobile
      ];
      environment = {
        etc."machine-id".text = "4d496f629fb84b19b5bb165a1ad52469\n";
        systemPackages = [self'.packages.nvim-qwerty];
      };
      vanilla-mobile = {
        device.oneplus-enchilada.enable = true;
        cache.enable = false;
        installer.enable = true;
      };
      nixpkgs = {
        config.allowUnfreePackages = [
          "oneplus-sdm845-firmware"
        ];
        hostPlatform = lib.mkDefault "aarch64-linux";
      };
      networking.hostName = "fido";
      nix.settings = {
        cores = 4;
        http-connections = 30;
        max-jobs = 1;
      };
      programs = {
        nh.flake = "/persistent/dotfiles";
        steam.enable = false;
      };
      security.nix-secrets = {
        enable = lib.mkForce false;
        storagePath = "/persistent/secrets";
      };
      # skip login
      services.greetd.settings.initial_session = {
        command = "uwsm start default";
        user = "clementine";
      };
      systemd = {
        /*
        # uh gotta double check this is right
        network.networks."30-wwan" = {
          matchConfig.Name = "rmnet_ipa0 qmapmux*";
          # mobileNetworkConfig.APN = "";
          networkConfig = {
            IPv6AcceptRA = false;
            LinkLocalAddressing = "no";
            LLDP = false;
          };
          linkConfig.RequiredForOnline = "no";
        };
        */
        tmpfiles.rules = [
          "L+ /var/lib/iwd/eduroam.8021x - - - - ${
            config.security.nix-secrets.secrets."clementine/wifi/eduroam".path
          }"
        ];
      };
      services.flatpak.enable = lib.mkForce false;
      time.timeZone = "Europe/Amsterdam";
    }
  );
}
