{...}: {
  services.aerospace.enable = true;

  services.aerospace.settings = {
    config-version = 2;
    key-mapping.preset = "qwerty";
    accordion-padding = 15;

    gaps = {
      inner.horizontal = 10;
      inner.vertical = 10;
      outer.left = 10;
      outer.right = 10;
      outer.top = 10;
      outer.bottom = 10;
    };

    persistent-workspaces = ["1" "2" "3" "4" "5" "6" "7" "8" "9" "0" "Σ" "Ω" "C"];

    mode.main.binding = {
      alt-enter = "exec-and-forget open -a wezterm --new";
      cmd-h = []; # Disable "hide application"
      cmd-alt-h = []; # Disable "hide others"
      alt-slash = "layout tiles horizontal vertical";
      alt-period = "layout accordion horizontal vertical";
      alt-comma = "layout horizontal vertical";

      alt-z = "fullscreen";
      alt-shift-z = "macos-native-fullscreen";

      alt-w = "close";
      alt-shift-w = "close-all-windows-but-current";
      alt-h = "focus --boundaries-action wrap-around-the-workspace left";
      alt-j = "focus --boundaries-action wrap-around-the-workspace down";
      alt-k = "focus --boundaries-action wrap-around-the-workspace up";
      alt-l = "focus --boundaries-action wrap-around-the-workspace right";

      alt-shift-h = "move left";
      alt-shift-j = "move down";
      alt-shift-k = "move up";
      alt-shift-l = "move right";

      alt-ctrl-h = "join-with left";
      alt-ctrl-j = "join-with down";
      alt-ctrl-k = "join-with up";
      alt-ctrl-l = "join-with right";

      alt-1 = "workspace 1";
      alt-shift-1 = "move-node-to-workspace 1";
      alt-2 = "workspace 2";
      alt-shift-2 = "move-node-to-workspace 2";
      alt-3 = "workspace 3";
      alt-shift-3 = "move-node-to-workspace 3";
      alt-4 = "workspace 4";
      alt-shift-4 = "move-node-to-workspace 4";
      alt-5 = "workspace 5";
      alt-shift-5 = "move-node-to-workspace 5";
      alt-6 = "workspace 6";
      alt-shift-6 = "move-node-to-workspace 6";
      alt-7 = "workspace 7";
      alt-shift-7 = "move-node-to-workspace 7";
      alt-8 = "workspace 8";
      alt-shift-8 = "move-node-to-workspace 8";
      alt-9 = "workspace 9";
      alt-shift-9 = "move-node-to-workspace 9";
      alt-0 = "workspace 0";
      alt-shift-0 = "move-node-to-workspace 0";
      alt-minus = "workspace Σ";
      alt-shift-minus = "move-node-to-workspace Σ";
      alt-equal = "workspace Ω";
      alt-shift-equal = "move-node-to-workspace Ω";

      alt-t = "workspace T";
      alt-shift-t = "move-node-to-workspace T";
      alt-y = "workspace Y";
      alt-shift-y = "move-node-to-workspace Y";
      alt-u = "workspace U";
      alt-shift-u = "move-node-to-workspace U";
      alt-i = "workspace I";
      alt-shift-i = "move-node-to-workspace I";
      alt-o = "workspace O";
      alt-shift-o = "move-node-to-workspace O";

      alt-x = "workspace X";
      alt-shift-x = "move-node-to-workspace X";
      alt-c = "workspace C";
      alt-shift-c = "move-node-to-workspace C";
      alt-v = "workspace V";
      alt-shift-v = "move-node-to-workspace V";
      alt-b = "workspace B";
      alt-shift-b = "move-node-to-workspace B";
      alt-n = "workspace N";
      alt-shift-n = "move-node-to-workspace N";

      alt-tab = "workspace-back-and-forth";
      alt-shift-tab = "move-workspace-to-monitor --wrap-around next";

      alt-m = "mode meta";
      alt-r = "mode resize";
    };

    mode.meta.binding = {
      esc = ["mode main"];
      r = ["flatten-workspace-tree" "mode main"]; # reset layout
      f = ["layout floating tiling" "mode main"]; # Toggle between floating and tiling layout
      c = ["close-all-windows-but-current" "mode main"]; # on current workspace
    };

    mode.resize.binding = {
      esc = "mode main";
      h = "resize width -10";
      j = "resize height +10";
      k = "resize height -10";
      l = "resize width +10";
      minus = "resize smart -10";
      equal = "resize smart +10";
    };

    on-window-detected = [
      {
        check-further-callbacks = true;
        "if".app-id = "com.apple.finder";
        run = ["layout floating"];
      }

      {
        "if" = {
          app-id = "com.microsoft.edgemac";
          window-title-regex-substring = "Bitwarden";
        };
        run = ["layout floating"];
        check-further-callbacks = false;
      }

      {
        "if" = {
          app-id = "com.microsoft.VSCode";
          during-aerospace-startup = false;
        };
        run = ["move-node-to-workspace --focus-follows-window C" "layout accordion"];
      }
    ];
  };
}
