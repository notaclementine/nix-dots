{
  moduleWithSystem,
  self,
  ...
}: {
  flake.hjemNixosModules.fido-hyprland = moduleWithSystem ({inputs'}: {
    lib,
    pkgs,
    ...
  }: let
    inherit (inputs'.hyprgrass.packages) hyprgrass;
    toggleKeyboard = "systemctl --user kill --signal=SIGRTMIN wvkbd.service";
    wvkbd = pkgs.wvkbd.overrideAttrs (old: {
      postPatch =
        (old.postPatch or "")
        + ''
          sed -i -e '/^static struct key keys_full\[\] = {/,/Last}/{s/4\.0, Code, KEY_SPACE/3.0, Code, KEY_SPACE/;/"Cmp", "Cmp"/a\  {"Sup", "Sup", 1.0, Mod, Super, .scheme = 1},' -e '}' layout.mobintl.h
        '';
    });
  in {
    imports = with self.hjemNixosModules; [
      hyprland
      presets-hyprland
    ];
    custom.hyprland.extraLuaConfig =
      lib.mkOrder 501
      /*
      lua
      */
      ''
        menu = "vicinae close || vicinae open"

        hl.monitor({
            output = "DSI-1",
            mode = "1080x2280@60",
            position = "0x0",
            scale = 1.5,
        })

        hl.monitor({
            output = "",
            mode = "preferred",
            position = "auto",
            scale = "auto",
        })

        for i = 1, 10 do
            local key = i % 10
            hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
            hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
        end

        hl.config({
            general = {
                gaps_in = 5,
                gaps_out = 20,
                border_size = 2,
                resize_on_border = false,
                allow_tearing = false,
                layout = "monocle",
            },
            cursor = {
                hide_on_touch = true,
                no_hardware_cursors = 1,
            },
            gestures = {
                workspace_swipe_cancel_ratio = 0.10,
            },
        })

        hl.layer_rule({
            name = "wvkbd",
            match = { namespace = "wvkbd" },
            order = -1,
            above_lock = 2,
            animation = "slide",
            blur = true,
        })

        -- Gestures:
        --
        -- change workspace          ←→ along bottom edge
        -- toggle keyboard           ↑ from bottom edge
        -- toggle app launcher       ↓ from top edge
        -- back and escape           ← from right edge, → from left edge
        -- cycle windows (monocle)   ↑ / ↓ from right edge (next / previous)
        -- close window              3 fingers ↓
        hl.plugin.load("${hyprgrass}/lib/libhyprgrass.so")

        if hl.plugin.hyprgrass then
            local function sendToWindow(key)
                return function()
                    local window = hl.get_active_window() or hl.get_last_window()
                    hl.dispatch(hl.dsp.send_shortcut({ mods = "", key = key, window = window }))
                end
            end

            local back = function()
                sendToWindow("XF86Back")()
                sendToWindow("Escape")()
            end

            hl.config({
                plugin = {
                    hyprgrass = {
                        sensitivity = 2.0,
                        edge_margin = 40,
                    },
                },
            })

            hl.plugin.hyprgrass.gesture({
                pattern = { kind = "edge", origin = "down", direction = "horizontal" },
                action = "workspace",
            })

            local binds = {
                { pattern = { kind = "edge", origin = "left", direction = "right" }, action = back },
                { pattern = { kind = "edge", origin = "right", direction = "left" }, action = back },
                {
                    pattern = { kind = "edge", origin = "right", direction = "up" },
                    action = hl.dsp.layout("cyclenext"),
                },
                {
                    pattern = { kind = "edge", origin = "right", direction = "down" },
                    action = hl.dsp.layout("cycleprev"),
                },
                {
                    pattern = { kind = "edge", origin = "down", direction = "up" },
                    action = hl.dsp.exec_cmd("${toggleKeyboard}"),
                },
                {
                    pattern = { kind = "edge", origin = "up", direction = "down" },
                    action = hl.dsp.exec_cmd(menu),
                },
                { pattern = { kind = "swipe", fingers = 3, direction = "down" }, action = hl.dsp.window.close() },
                { pattern = { kind = "edge", origin = "left", direction = "down" }, action = hl.dsp.window.close() },
                {
                    pattern = { kind = "edge", origin = "left", direction = "up" },
                    action = hl.dsp.exec_cmd(terminal),
                },
            }

            for _, bind in ipairs(binds) do
                hl.plugin.hyprgrass.bind(bind)
            end
        end
      '';

    presets.hyprland = [
      "animations"
      "keybinds"
      "rules"
      "settings"
    ];

    packages = [wvkbd];
    systemd.services = {
      alert-slider = {
        description = "Alert slider blanks screen and disables touch";
        after = ["graphical-session.target"];
        partOf = ["graphical-session.target"];
        wantedBy = ["graphical-session.target"];
        serviceConfig = {
          Restart = "on-failure";
          ExecStart =
            pkgs.writers.writePython3 "alert-slider" {
              libraries = [pkgs.python3Packages.evdev];
              flakeIgnore = ["E501"];
            }
            /*
            python
            */
            ''
              import subprocess
              import evdev

              TOUCH = "synaptics-s3706b"
              SND_PROFILE = 0x22


              def hypr(code):
                  subprocess.run(["/run/current-system/sw/bin/hyprctl", "eval", code])


              def apply(value):
                  touch = "true" if value == 2 else "false"
                  dpms = "off" if value == 0 else "on"
                  hypr(f'hl.device({{ name = "{TOUCH}", enabled = {touch} }})')
                  hypr(f'hl.dispatch(hl.dsp.dpms({{ action = "{dpms}" }}))')


              dev = evdev.InputDevice("/dev/input/alert-slider")
              apply(dev.absinfo(SND_PROFILE).value)
              for event in dev.read_loop():
                  if event.type == evdev.ecodes.EV_ABS and event.code == SND_PROFILE:
                      apply(event.value)
            '';
        };
      };

      wvkbd = {
        description = "On-screen keyboard";
        after = ["graphical-session.target"];
        partOf = ["graphical-session.target"];
        wantedBy = ["graphical-session.target"];
        serviceConfig = {
          ExecStart = lib.concatStringsSep " " [
            (lib.getExe' wvkbd "wvkbd-mobintl")
            "--hidden"
            "-H 450"
            "-L 260"
            "-R 5"
            "--alpha 240"
            "--fn 'Sans 18'"
          ];
          Restart = "on-failure";
        };
      };
    };
  });
}
