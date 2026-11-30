{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.fido = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      fido-config
      fido-hjem
      limine
      lix
      mobile
    ];
  };
}
