{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.kaie = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      asahi
      clementine-graphical
      hyprland
      kaie-config
      kaie-hardware
      kaie-hjem
      limine
      lix
      preservation
      self.secretModules.clementine-eduroam
    ];
  };
}
