{self, ...}: {
  flake.hjemDarwinModules.graphical.imports = with self; [
    hjemDarwinModules.headless
  ];
  flake.hjemNixosModules.graphical = {
    imports = with self; [
      hjemNixosModules.beer
      hjemNixosModules.easyeffects
      hjemNixosModules.headless
      hjemNixosModules.swaybg
    ];
    xdg.config.files = {
      "xdg-terminals.list".text = ''
        beer.desktop
      '';
    };
  };
}
