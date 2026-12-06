{
  flake.nixosModules.wireless = {
    networking.wireless = {
      enable = false;
      iwd = {
        enable = true;
        settings = {
          General = {
            AddressRandomization = "none";
            EnableNetworkConfiguration = true;
          };
          Network = {
            EnableIPv6 = true;
            NameResolvingService = "systemd";
          };
          Settings.AutoConnect = true;
        };
      };
    };

    systemd.network.networks."10-unmanaged-wlan" = {
      matchConfig.Type = "wlan";
      linkConfig.Unmanaged = "yes";
    };

    system.nixos-core.persistence.stores."/persistent".directories = [
      "/var/lib/iwd"
    ];
  };
}
