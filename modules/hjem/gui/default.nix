{
  config,
  lib,
  ...
}: let
  cfg = config.wortel.gui;
in {
  options.wortel.gui = {
    enable = lib.mkEnableOption "default set of gui programs and configuration";
  };

  imports = [
    ./luciole.nix
    ./kitty.nix
  ];

  config.wortel.gui = lib.mkIf cfg.enable {
    luciole.enable = true;
    kitty.enable = true;
  };
}
