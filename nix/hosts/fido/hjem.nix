{self, ...}: {
  flake.nixosModules.fido-hjem = {pkgs, ...}: {
    hjem.users.clementine = {
      imports = with self.hjemNixosModules; [
        fido-hyprland
      ];
      packages = with pkgs; [
        plezy
      ];
      theme.wallpaper = "frieren-01.png";
    };
  };
}
