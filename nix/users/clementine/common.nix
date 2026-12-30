{
  moduleWithSystem,
  self,
  ...
}: {
  flake.commonModules = {
    clementine-graphical = moduleWithSystem ({inputs', ...}: {pkgs, ...}: {
      imports = with self; [
        secretModules.clementine-graphical
      ];
      environment.systemPackages = [
        inputs'.sable.packages.sable-desktop
        pkgs.yubikey-manager
      ];
    });
    clementine-headless = {pkgs, ...}: {
      imports = with self; [
        secretModules.clementine-headless
      ];
      hjem.users.clementine = {
        enable = true;
        user = "clementine";
      };
      users.users.clementine = {
        description = "Clémentine Alecks";
        openssh.authorizedKeys.keys = [
          "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIILd7radoI+ZnYz/NKDVLBDH8zFdq6r2I/gP0HuZGs0gAAAABHNzaDo= ssh:"
        ];
        shell = pkgs.fish;
      };
    };
  };
}
