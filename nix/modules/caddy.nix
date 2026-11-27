{
  flake.nixosModules.caddy = {
    services.caddy = {
      enable = true;
      email = "me@econnah.uk";
      globalConfig = ''
        servers {
          timeouts {
            idle 1m
          }
        }
      '';
      extraConfig = ''
        (internal_only) {
          @outside not remote_ip private_ranges 100.64.0.0/10 fd7a:115c:a1e0::/48
          abort @outside
        }
      '';
    };
    system.nixos-core.persistence.stores."/persistent".directories = [
      {
        group = "caddy";
        owner = "caddy";
        target = "/var/lib/caddy";
      }
    ];
  };
}
