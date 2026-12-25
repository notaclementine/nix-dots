{
  lib,
  not-nix,
  self,
  ...
}: {
  flake = let
    theme = lib.path.append (not-nix "themes/oledppuccin");
  in {
    hjemCommonModules.oledppuccin = {
      rum.programs.kitty.settings.include = "oledppuccin.conf";
      xdg.config.files = {
        "bat/config".text = "--theme='oledppuccin'";
        "bat/themes/oledppuccin.tmTheme".source = theme "bat.tmTheme";
        "eza/theme.yml".source = theme "eza.yml";
        "fish/conf.d/00-theme.fish".text = ''
          fish_config theme choose oledppuccin
        '';
        "fish/themes/oledppuccin.theme".source = theme "fish.theme";
        "kitty/diff.conf".source = theme "kitty/diff.conf";
        "kitty/oledppuccin.conf".source = theme "kitty/oledppuccin.conf";
      };
    };
    hjemDarwinModules.oledppuccin = {config, ...}: {
      imports = with self; [
        hjemCommonModules.oledppuccin
        hjemDarwinModules.themes-shared
      ];
      environment.sessionVariables.EZA_CONFIG_DIR = "${config.xdg.config.directory}/eza";
    };
    hjemNixosModules.oledppuccin = {
      config,
      pkgs,
      ...
    }: let
      qtTheme = ''
        [Appearance]
        color_scheme_path=${theme "qt.conf"}
        custom_palette=true
        style=kvantum-dark
      '';
    in {
      imports = with self; [
        hjemCommonModules.oledppuccin
        hjemNixosModules.themes-shared
      ];
      environment.sessionVariables = {
        BEER_CONFIG = "${config.xdg.config.directory}/beer/beer.toml:${theme "beer.toml"}";
      };
      rum.misc.gtk = {
        packages = [
          (pkgs.magnetic-catppuccin-gtk.override {
            accent = ["mauve"];
            shade = "dark";
            tweaks = ["black"];
          })
        ];
        settings = {
          theme-name = "Catppuccin-GTK-Mauve-Dark-BK";
          application-prefer-dark-theme = 1;
        };
      };
      xdg = {
        config.files = {
          "jolt/config.toml" = {
            generator = (pkgs.formats.toml {}).generate "config.toml";
            value = {
              appearance = "dark";
              theme = "oledppuccin";
              refresh_ms = 2000;
              show_graph = true;
              graph_metric = "merged";
              process_count = 50;
              energy_threshold = 0.5;
              merge_mode = true;
              transparent_background = false;
              forecast_window_secs = 300;
              excluded_processes = [];
              log_level = "info";
              history = {
                background_recording = false;
                sample_interval_secs = 60;
                retention_raw_days = 30;
                retention_hourly_days = 180;
                retention_daily_days = 0;
                retention_sessions_days = 90;
                max_database_mb = 500;
              };
              units = {
                energy = "wh";
                temperature = "celsius";
                data_size = "si";
              };
            };
          };
          "jolt/themes/oledppuccin.toml" = {
            generator = (pkgs.formats.toml {}).generate "config.toml";
            value = {
              name = "oledppuccin";
              dark = {
                bg = "#000000";
                dialog_bg = "#313244";
                fg = "#cdd6f4";
                accent = "#89b4fa";
                accent_secondary = "#cba6f7";
                highlight = "#f9e2af";
                muted = "#9399b2";
                success = "#a6e3a1";
                warning = "#fab387";
                danger = "#f38ba8";
                border = "#45475a";
                selection_bg = "#585b70";
                selection_fg = "#cdd6f4";
                graph_line = "#89b4fa";
              };
            };
          };
          "qt5ct/qt5ct.conf".text = qtTheme;
          "qt6ct/qt6ct.conf".text = qtTheme;
          "Kvantum/oledppuccin/oledppuccin.svg".source = theme "kvantum/oledppuccin.svg";
          "Kvantum/oledppuccin/oledppuccin.kvconfig".source = theme "kvantum/oledppuccin.kvconfig";
          "Kvantum/kvantum.kvconfig".text = ''
            [General]
             theme=oledppuccin
          '';
        };
        data.files = {
          "PrismLauncher/themes/oledppuccin/theme.json".source = theme "prismlauncher/theme.json";
          "PrismLauncher/themes/oledppuccin/themeStyle.css".source = theme "prismlauncher/themeStyle.css";
        };
      };
    };
    nixosModules.oledppuccin = {
      boot.loader.limine = {
        extraConfig = builtins.readFile (theme "limine.conf");
        style.interface.branding = "";
      };
      services = {
        bootvine.settings.colors = {
          header = {
            host-background = 5;
            system-background = 4;
            generation-background = 6;
            kernel-background = 2;
          };
          phases.current = 5;
          tree = {
            target = 5;
            current-root-target = 5;
            running-marker = 5;
          };
          timeline = {
            phase = 5;
            running = 5;
          };
          footer.running = 5;
          password.frame = 5;
        };

        kmscon.config = {
          palette = "custom";

          palette-black = "69,71,90";
          palette-red = "243,139,168";
          palette-green = "166,227,161";
          palette-yellow = "249,226,175";
          palette-blue = "137,180,250";
          palette-magenta = "203,166,247";
          palette-cyan = "148,226,213";
          palette-light-grey = "186,194,222";

          palette-dark-grey = "88,91,112";
          palette-light-red = "243,139,168";
          palette-light-green = "166,227,161";
          palette-light-yellow = "249,226,175";
          palette-light-blue = "137,180,250";
          palette-light-magenta = "203,166,247";
          palette-light-cyan = "148,226,213";
          palette-white = "166,173,200";

          palette-foreground = "205,214,244";
          palette-background = "0,0,0";
        };
      };

      console.colors = [
        "000000"
        "f38ba8"
        "a6e3a1"
        "f9e2af"
        "89b4fa"
        "cba6f7"
        "94e2d5"
        "bac2de"
        "585b70"
        "f38ba8"
        "a6e3a1"
        "f9e2af"
        "89b4fa"
        "cba6f7"
        "94e2d5"
        "a6adc8"
      ];
    };
  };
}
