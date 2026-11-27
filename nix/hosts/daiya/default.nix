{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.daiya = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      inputs.brewery.nixosModules.default
      caddy
      clementine-headless
      daiya-brewery
      daiya-circus
      daiya-config
      daiya-hardware
      headless
      limine
      technitium
    ];
  };
}
