{
  flake.secretModules = {
    clementine-headless = {
      security.nix-secrets.secrets = {
        "clementine/linux" = {
          neededForUsers = true;
          recipients = [
            "anju"
            "annette"
            "daiya"
            "fido"
            "kaie"
            "shin"
            "yubikey"
          ];
        };
      };
    };
    clementine-graphical = {
      security.nix-secrets.secrets = {
        "clementine/halloy" = {
          group = "clementine";
          owner = "clementine";
          recipients = [
            "annette"
            "fido"
            "kaie"
            "shin"
            "yubikey"
          ];
        };
      };
    };
    clementine-eduroam = {
      security.nix-secrets.secrets."clementine/wifi/eduroam".recipients = [
        "fido"
        "kaie"
        "yubikey"
      ];
    };
  };
}
