{self, ...}: {
  flake.nixosModules.fido-hjem = {
    hjem.users.nixos = {
      imports = with self.hjemNixosModules; [
        headless
      ];
    };
  };
}
