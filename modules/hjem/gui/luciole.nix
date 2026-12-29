{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.wortel.gui.luciole;
in {
  options.wortel.gui.luciole = {
    enable = lib.mkEnableOption "Noctalia's file manager. Will be set to default in nixos modules.";
  };

  config = lib.mkIf cfg.enable {
    # To make luciole work with trash and remote folders,
    # nixos.services.gvfs must be enabled. This is already done.
    # To make luciole be the main file picker, nixos.xdg.portal needs to be configured.
    # This is also done somewhere else...
    #
    # Maybe dendritic pattern isn't so bad after all.
    packages = [
      pkgs.luciole
    ];

    xdg.config.files."luciole/config.toml" = {
      generator = (pkgs.formats.toml {}).generate "luciole-config.toml";
      value = {
        schema_version = 1;
        browser = {
          show_hidden = true;
          chooser_show_preview = true;

          always_show_tab_bar = false;
          center_tabs = true;
        };
      };
    };
  };
}
