{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.fido = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      self.secretModules.clementine-eduroam
      clementine-graphical
      fido-config
      fido-hjem
      hyprland
      limine
      lix
      mobile
    ];
  };
}
