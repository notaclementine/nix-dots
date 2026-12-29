{self, ...}: {
  flake.nixosModules.kaie-hjem = {pkgs, ...}: {
    hjem.users.clementine = {
      imports = with self.hjemNixosModules; [
        easyeffects
        kaie-hyprland
        modprobed-db
      ];
      packages = with pkgs; [
        (chromium.override {enableWideVine = true;})
        moonlight-qt
        plezy
      ];
      theme.wallpaper = "frieren-01.png";
    };
  };
}
