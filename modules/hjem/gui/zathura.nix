{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.wortel.gui.zathura;
in {
  options.wortel.gui.zathura = {
    enable = lib.mkEnableOption "a nice, keyboard controlled, pdf viewer";
  };

  config = lib.mkIf cfg.enable {
    packages = [
      pkgs.zathura
    ];

    # Copy text to main clipboard on select, instead of the weird 'primary' clipboard
    xdg.config.files."zathura/zathurarc".text = ''
      set selection-clipboard "clipboard"
    '';
  };
}
