{moduleWithSystem, ...}: {
  flake.nixosModules.anju-config = moduleWithSystem ({self', ...}: {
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
    networking.hostName = "anju";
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
    security.nix-secrets.identityPaths = [
      "/persistent/trucs/age-identity.txt"
      "/persistent/trucs/age-identity-pq.txt"
    ];
    services = {
      caddy.virtualHosts."assets.clementine.moe".extraConfig = ''
        root * /swimming-pool/assets
        file_server browse
      '';
      openssh.settings.PasswordAuthentication = false; # force login to only yubikey
      tailscale.useRoutingFeatures = lib.mkForce "both";
    };
    systemd.network.links."10-ethernet".linkConfig = {
      GenericReceiveOffloadUDPForwarding = true;
      GenericReceiveOffloadList = false;
    };
    time.timeZone = "Europe/London";
    users = {
      mutableUsers = false;
      users.clementine.hashedPasswordFile = config.security.nix-secrets.secrets."clementine/linux".path;
    };
  });
}
