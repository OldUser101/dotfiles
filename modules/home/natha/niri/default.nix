{
  pkgs,
  config,
  lib,
  ...
}:

with lib;
let
  cfg = config.olduser101.niri;
in
{
  options.olduser101.niri = {
    enable = mkOption {
      type = types.bool;
      default = true;
      description = "Enable Niri configuration";
    };

    autoStart = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Shell commands to run on startup";
    };

    outputs = mkOption {
      type = types.attrs;
      default = { };
      description = "Output configuration";
    };
  };

  config = mkIf cfg.enable {
    wayland.windowManager.niri =
      let
        autoStart = builtins.map (s: { spawn-sh-at-startup = s; }) cfg.autoStart;
        outputs = builtins.map (x: {
          output = {
            _args = [ "${x.name}" ];
          }
          // x.value;
        }) (attrsToList cfg.outputs);
      in
      {
        enable = true;
        settings = {
          input = {
            keyboard.xkb = {
              layout = "gb";
              options = "compose:ralt";
            };

            touchpad = {
              tap = { };
              dwt = { };
              dwtp = { };
              natural-scroll = { };
            };

            warp-mouse-to-focus = { };
            focus-follows-mouse = { };
          };

          layout = {
            gaps = 15;
            center-focused-column = "never";
            always-center-single-column = { };

            preset-column-widths._children = [
              { proportion = 0.5; }
              { proportion = 0.8; }
              { proportion = 1.0; }
            ];

            default-column-width.proportion = 0.8;

            focus-ring = {
              width = 2;
              active-color = "#cba6f7";
              inactive-color = "#00000000";
            };

            border.off = { };

            struts = {
              left = 20;
              right = 20;
            };
          };

          gestures = {
            hot-corners.off = { };
          };

          binds = {
            "Mod+Return".spawn-sh = "${pkgs.alacritty}/bin/alacritty msg create-window";
            "Mod+F".spawn = "${pkgs.firefox}/bin/firefox";
            "Mod+Comma".spawn = "${pkgs.nlock}/bin/nlock";
            "Mod+Space".spawn = "${pkgs.fuzzel}/bin/fuzzel";

            "Mod+Tab" = {
              _props.repeat = false;
              press.spawn-sh = "${pkgs.wl-overlay}/bin/wl-overlayctl overlay show";
              release.spawn-sh = "${pkgs.wl-overlay}/bin/wl-overlayctl overlay hide";
            };

            "Mod+Q" = {
              _props.repeat = false;
              close-window = { };
            };

            "Mod+Left".focus-column-left = { };
            "Mod+Right".focus-column-right = { };
            "Mod+Up".focus-workspace-up = { };
            "Mod+Down".focus-workspace-down = { };

            "Mod+Shift+Left".move-column-left = { };
            "Mod+Shift+Right".move-column-right = { };
            "Mod+Shift+Up".move-workspace-up = { };
            "Mod+Shift+Down".move-workspace-down = { };

            "Mod+Ctrl+Left".focus-monitor-left = { };
            "Mod+Ctrl+Right".focus-monitor-right = { };
            "Mod+Ctrl+Up".focus-monitor-up = { };
            "Mod+Ctrl+Down".focus-monitor-down = { };

            "Mod+WheelScrollUp" = {
              _props.cooldown-ms = 150;
              focus-workspace-up = { };
            };
            "Mod+WheelScrollDown" = {
              _props.cooldown-ms = 150;
              focus-workspace-down = { };
            };
            "Mod+Shift+WheelScrollUp" = {
              _props.cooldown-ms = 150;
              focus-column-left = { };
            };
            "Mod+Shift+WheelScrollDown" = {
              _props.cooldown-ms = 150;
              focus-column-right = { };
            };

            "Mod+X".switch-preset-column-width = { };
            "Mod+Shift+F".fullscreen-window = { };
            "Mod+Minus".set-column-width = "-10%";
            "Mod+Equal".set-column-width = "+10%";

            "Mod+V".toggle-window-floating = { };

            "Print".screenshot = { };
            "Mod+S".screenshot = { };
            "Mod+Shift+S".screenshot-screen = { };
            "Mod+Ctrl+S".screenshot-window = { };

            "Mod+Shift+E".quit = { };

            "XF86AudioRaiseVolume".spawn-sh =
              "${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
            "XF86AudioLowerVolume".spawn-sh =
              "${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
            "XF86AudioMute".spawn-sh = "${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
            "XF86AudioMicMute".spawn-sh =
              "${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";

            "XF86MonBrightnessUp".spawn-sh = "${pkgs.brightnessctl} --class=backlight set 5%+";
            "XF86MonBrightnessDown".spawn-sh = "${pkgs.brightnessctl} --class=backlight set 5%-";
          };

          cursor = {
            xcursor-theme = "Niko";
            xcursor-size = 12;
          };

          prefer-no-csd = { };
          animations.off = { };
          window-rule.clip-to-geometry = true;
          hotkey-overlay.skip-at-startup = { };
          screenshot-path = "~/pictures/Screenshot_%Y-%m-%d_%H-%M-%S.png";

          _children = autoStart ++ outputs;
        };
      };

    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      package = pkgs.niko-cursors;
      name = "Niko";
      size = 12;
    };

    home.file.".XCompose".source = ./xcompose;

    home.sessionVariables = {
      _JAVA_AWT_WM_NONREPARENTING = 1;
    };

    home.packages = [
      pkgs.xwayland-satellite
    ];
  };
}
