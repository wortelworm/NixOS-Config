{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.wortel.shell.nushell;
in {
  # Nice for scripting, unfortunately there are way more completions for fish.
  options.wortel.shell.nushell = {
    enable = lib.mkEnableOption "nice shell for scripting";
  };

  config = lib.mkIf cfg.enable {
    packages = [pkgs.nushell];

    xdg.config.files."nushell/config.nu".source = ./config.nu;
  };
}
