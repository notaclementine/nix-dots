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
    hyprgrass = inputs'.hyprgrass.packages.hyprgrass;
    toggleKeyboard = "systemctl --user kill --signal=SIGRTMIN wvkbd.service";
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
        menu = "vicinae toggle"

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

        -- Gestures from vanilla-mobile-nixos' Hyprland example:
        --
        -- change workspace          ←→ along bottom edge
        -- close window              3 fingers ↓
        -- kill window               4 fingers ↓
        -- fullscreen window         3 fingers ↑
        -- float window              3 finger tap
        -- drag window               3 finger long press
        -- move window ±1 workspace  3 fingers → / ←
        -- back and escape           ← from right edge, → from left edge
        -- forward                   ↖ or ↗ from right edge
        -- toggle keyboard           ↑ from bottom edge
        -- toggle app launcher       ↗ from bottom edge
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
                        sensitivity = 5.0,
                        edge_margin = 30,
                    },
                },
            })

            hl.plugin.hyprgrass.gesture({
                pattern = { kind = "edge", origin = "down", direction = "horizontal" },
                action = "workspace",
            })

            local binds = {
                { pattern = { kind = "swipe", fingers = 3, direction = "down" }, action = hl.dsp.window.close() },
                { pattern = { kind = "swipe", fingers = 4, direction = "down" }, action = hl.dsp.window.kill() },
                {
                    pattern = { kind = "swipe", fingers = 3, direction = "up" },
                    action = hl.dsp.window.fullscreen({ mode = "fullscreen" }),
                },
                { pattern = { kind = "tap", fingers = 3 }, action = hl.dsp.window.float() },
                { pattern = { kind = "longpress", fingers = 3 }, action = hl.dsp.window.drag(), mouse = true },
                {
                    pattern = { kind = "swipe", fingers = 3, direction = "right" },
                    action = hl.dsp.window.move({ workspace = "+1" }),
                },
                {
                    pattern = { kind = "swipe", fingers = 3, direction = "left" },
                    action = hl.dsp.window.move({ workspace = "-1" }),
                },
                { pattern = { kind = "edge", origin = "right", direction = "left" }, action = back },
                { pattern = { kind = "edge", origin = "left", direction = "right" }, action = back },
                { pattern = "edge:r:lu", action = sendToWindow("XF86Forward") },
                { pattern = "edge:r:ru", action = sendToWindow("XF86Forward") },
                {
                    pattern = { kind = "edge", origin = "down", direction = "up" },
                    action = hl.dsp.exec_cmd("${toggleKeyboard}"),
                },
                { pattern = "edge:d:ru", action = hl.dsp.exec_cmd(menu) },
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

    packages = [pkgs.wvkbd];
    systemd.services.wvkbd = {
      description = "On-screen keyboard";
      after = ["graphical-session.target"];
      partOf = ["graphical-session.target"];
      wantedBy = ["graphical-session.target"];
      serviceConfig = {
        ExecStart = lib.concatStringsSep " " [
          (lib.getExe' pkgs.wvkbd "wvkbd-mobintl")
          "--hidden"
          "-H 350"
          "-L 200"
          "-R 5"
          "--alpha 240"
        ];
        Restart = "on-failure";
      };
    };
  });
}
