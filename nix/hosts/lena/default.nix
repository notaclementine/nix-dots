{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.lena = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      asahi
      btrfs-ephemeral
      clementine-graphical
      hyprland
      lena-config
      lena-hardware
      lena-hjem
      limine
      lix
      self.secretModules.clementine-eduroam
    ];
  };
}
