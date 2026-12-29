{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.wortel.gui.kitty;

  # From hjem-rum
  kittyKeyValue = pkgs.formats.keyValue {
    listsAsDuplicateKeys = true;
    mkKeyValue = lib.generators.mkKeyValueDefault {} " ";
  };
in {
  # TODO: maybe ghostty is a beter terminal for minimal configuration
  #   but it is also libadwaita...
  options.wortel.gui.kitty = {
    enable = lib.mkEnableOption "Feature-rich terminal emulator";
  };

  config = lib.mkIf cfg.enable {
    packages = [pkgs.kitty];

    xdg.config.files."kitty/kitty.conf" = {
      generator = kittyKeyValue.generate "kitty.conf";
      value = {
        # Because we don't disable shell_integration,
        # kitty will manage it automagically for us.
        # (Used to be 'no-rc' from home-manager)
        # TODO: fix cursor, block -> bar
        shell_integration = "no-rc";

        # Disable unnecessary things
        enable_audio_bell = false;

        # Appearance
        background_opacity = 0.65;
        background_blur = 5;
        placement_strategy = "top-left";

        # This font should already be installed.
        font_family = "JetBrainsMono Nerd Font";

        # Keybindings:
        # make ctrl+backspace work
        # font resizing should be one window only
        map = [
          "ctrl+BACKSPACE send_key ctrl+w"

          "ctrl+shift+equal change_font_size current +2.0"
          "ctrl+shift+plus change_font_size current +2.0"
          "ctrl+shift+kp_add change_font_size current +2.0"
          "ctrl+shift+minus change_font_size current -2.0"
          "ctrl+shift+kp_subtract change_font_size current -2.0"
          "ctrl+shift+backspace change_font_size current 0"
        ];
      };
    };

    # Copied from https://sw.kovidgoyal.net/kitty/shell-integration/#manual-shell-integration
    # This makes kitty render cursor dynamically as line or block, among other things.
    wortel.shell.fish.interactiveShellInit = ''
      if set -q KITTY_INSTALLATION_DIR
        set --global KITTY_SHELL_INTEGRATION "no-rc"
        source "$KITTY_INSTALLATION_DIR/shell-integration/fish/vendor_conf.d/kitty-shell-integration.fish"
        set --prepend fish_complete_path "$KITTY_INSTALLATION_DIR/shell-integration/fish/vendor_completions.d"
      end
    '';
  };
}
