{moduleWithSystem, ...}: {
  flake.nixosModules.daiya-config = moduleWithSystem ({self', ...}: {
    config,
    lib,
    ...
  }: {
    environment.systemPackages = [
      self'.packages.nvim-qwerty
    ];
    boot.loader = {
      efi.canTouchEfiVariables = lib.mkForce false;
      limine.efiInstallAsRemovable = true;
    };
    networking.hostName = "daiya";
    nix.settings = {
      experimental-features = [
        "pipe-operators"
      ];
      cores = 4;
      http-connections = 100;
      max-jobs = 4;
      secret-key-files = [config.security.nix-secrets.secrets."nix-cache-key".path];
    };
    programs.nh.flake = "/persistent/dotfiles";
    security.nix-secrets.identityPaths = ["/persistent/keys/age-identity.txt"];
    services = {
      openssh.settings.PasswordAuthentication = false; # force login to only yubikey
      tailscale.useRoutingFeatures = lib.mkForce "both";
    };
    systemd.network.links."10-enp0s6" = {
      matchConfig.MACAddress = "02:00:17:10:ec:9c";
      linkConfig = {
        NamePolicy = "keep kernel database onboard slot path";
        GenericReceiveOffloadUDPForwarding = true;
        GenericReceiveOffloadList = false;
      };
    };
    time.timeZone = "Europe/London";
    users = {
      mutableUsers = false;
      users = {
        clementine.hashedPasswordFile = config.security.nix-secrets.secrets."clementine/linux".path;
      };
    };
  });
}
