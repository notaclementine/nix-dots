{
  self,
  not-nix,
  ...
}: {
  flake.hjemNixosModules.ewan = {
    pkgs,
    lib,
    ...
  }: {
    imports = with self.hjemNixosModules; [
      graphical
      oledppuccin
      vicinae
    ];
    environment.sessionVariables.EDITOR = "nvim";
    packages = with pkgs; [
      libreoffice
      prismlauncher
      signal-desktop
      vesktop
    ];
    rum.programs.git = {
      settings = {
        core = {
          editor = "nvim";
        };
        diff = {
          tool = "vimdiff";
        };
        init = {
          defaultBranch = "main";
        };
        pull = {
          ff = "only";
        };
        push = {
          autoSetupRemote = true;
        };
        user = {
          name = "Ewan Alecks";
        };
      };
    };
    xdg.config.files = {
      "jj/config.toml" = {
        generator = (pkgs.formats.toml {}).generate "config.toml";
        value = {
          aliases = {
            pull-pr = {
              definition = [
                "util"
                "exec"
                "--"
                "bash"
                "-c"
                "set -euo pipefail; git fetch $0 pull/$1/head:$2"
              ];
              doc = "A convenient alias to pull a pr $1 from remote $0 into branch $2";
            };
          };

          template-aliases = {
            "format_short_signature(signature)" = ''
              coalesce(signature.name(), name_placeholder)
            '';
          };
          ui = {
            default-command = "log";
            diff-editor = ":builtin";
            diff-formatter = [
              "kitten"
              "diff"
              "$left"
              "$right"
            ];
            editor = "nvim";
            merge-editor = ":builtin";
          };
          user = {
            name = "Ewan Alecks";
          };
        };
      };
    };
    custom.hyprland.extraLuaConfig =
      lib.mkOrder 502
      /*
      lua
      */
      ''
        hl.bind("mouse:276", hl.dsp.exec_cmd("${not-nix "ewan/autoclicker.sh"}"))
        hl.bind("F6", hl.dsp.exec_cmd("${not-nix "ewan/antiafk.sh"}"))
        hl.bind("F7", hl.dsp.exec_cmd("${not-nix "ewan/fspam.sh"}"))
      '';
  };
}
