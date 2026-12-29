{pkgs, ...}: {
  # Has been largely replaced by kitty, but
  # here to stay as a backup if I mess up
  #    Note: if alacritty cannot find the font,
  #      it will glitch and do something weird
  programs.alacritty = {
    enable = true;
    settings = {
      general.import = [
        "${pkgs.alacritty-theme}/share/alacritty-theme/xterm.toml"
      ];
      cursor = {
        style = {
          shape = "Beam";
          blinking = "On";
        };
        vi_mode_style = {
          shape = "Block";
          blinking = "Off";
        };
        blink_interval = 500;
        thickness = 0.175;
      };
      font.normal.family = "JetBrainsMono Nerd Font";
      window = {
        blur = true;
        opacity = 0.85;
        position = {
          x = 100;
          y = 100;
        };
      };
      keyboard.bindings = [
        {
          key = "F11";
          mods = "Control";
          action = "ToggleFullscreen";
        }
        {
          key = "Backspace";
          mods = "Control";
          # this is ^W
          chars = "\\u0017";
        }
      ];
    };
  };
}
