{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.kaie = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      asahi
      btrfs-ephemeral
      clementine-graphical
      hyprland
      kaie-config
      kaie-hardware
      kaie-hjem
      limine
      lix
      self.secretModules.clementine-eduroam
    ];
  };
}
