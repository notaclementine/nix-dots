{
  flake.nixosModules.technitium = {
    config,
    lib,
    ...
  }: let
    nameservers = {
      anju = "ns1.clementine.moe";
      daiya = "ns2.clementine.moe";
    };
  in {
    services.technitium-dns-server.enable = true;

    systemd.services.technitium-dns-server = {
      environment = {
        DNS_SERVER_DOMAIN = nameservers.${config.networking.hostName};
        DNS_SERVER_ADMIN_PASSWORD_FILE = "%d/admin-password";
        DNS_SERVER_RECURSION = "UseSpecifiedNetworkACL";
        DNS_SERVER_RECURSION_NETWORK_ACL = lib.concatStringsSep ", " [
          "127.0.0.0/8"
          "::1"
          "10.0.0.0/8"
          "172.16.0.0/12"
          "192.168.0.0/16"
          "100.64.0.0/10"
          "fd7a:115c:a1e0::/48"
        ];
        DNS_SERVER_LOG_USING_LOCAL_TIME = "true";
      };
      serviceConfig.LoadCredential = [
        "admin-password:${config.security.nix-secrets.secrets."other/technitium/admin-password".path}"
      ];
    };

    boot.kernel.sysctl = {
      "net.ipv4.ip_nonlocal_bind" = 1;
      "net.ipv6.ip_nonlocal_bind" = 1;
    };

    networking.firewall = {
      allowedTCPPorts = [53];
      allowedUDPPorts = [53];
    };

    security.nix-secrets.secrets."other/technitium/admin-password".recipients = [
      "anju"
      "daiya"
      "yubikey"
    ];

    system.nixos-core.persistence.stores."/persistent".directories = [
      {
        target = "/var/lib/private/technitium-dns-server";
        mode = "0700";
        parent = {
          enable = true;
          mode = "0700";
        };
      }
    ];
  };
}
