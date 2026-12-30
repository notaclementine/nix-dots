{
  moduleWithSystem,
  self,
  ...
}: {
  flake.darwinModules.annette-config = moduleWithSystem ({
    inputs',
    self',
    ...
  }: {pkgs, ...}: {
    imports = [self.darwinModules.secrets];

    system.configurationRevision = self.rev or self.dirtyRev or null;
    system.stateVersion = 6;
    nixpkgs.hostPlatform = "aarch64-darwin";

    users = {
      knownUsers = ["clementine"];
      knownGroups = ["rafware" "clementine"];
      users.clementine = {
        uid = 2026;
        gid = 2026;
      };
      groups = {
        clementine.gid = 2026;
        rafware.gid = 6767;
      };
    };

    programs = {
      nh.flake = "/Users/clementine/Documents/repos/nix-dots";
      fish.shellInit = "umask 0002";
      zsh.shellInit = "umask 0002";
    };

    environment.systemPackages = [pkgs.openssh self'.packages.nvim-qwerty];
    environment.variables.SSH_AUTH_SOCK = "$HOME/.ssh/agent.sock";

    launchd.user.agents.ssh-agent.serviceConfig = {
      ProgramArguments = [
        "/bin/sh"
        "-c"
        "rm -f $HOME/.ssh/agent.sock; exec ${pkgs.openssh}/bin/ssh-agent -D -a $HOME/.ssh/agent.sock"
      ];
      RunAtLoad = true;
      KeepAlive = true;
    };

    networking = {
      hostName = "annette";
      computerName = "annette";
    };

    system.activationScripts.postActivation.text = ''
      launchctl config user umask 002
    '';

    security.nix-secrets.identityPaths = [
      "/Users/clementine/.config/nix-secrets/age-identity.txt"
      "/Users/clementine/.config/nix-secrets/age-identity-pq.txt"
      "/Users/clementine/.config/nix-secrets/age-identity-yubi.txt"
    ];
  });
}
