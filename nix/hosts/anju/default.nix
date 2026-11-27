{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.anju = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      anju-config
      anju-disko
      anju-hardware
      caddy
      clementine-headless
      headless
      limine
      technitium
    ];
  };
}
