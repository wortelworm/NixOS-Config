{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.wortel.shell.zoxide;
in {
  options.wortel.shell.zoxide = {
    enable = lib.mkEnableOption "Fast, learning cd";

    fishIntegration = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Adds 'z' command and lets zoxide keep track of directories.";
    };
  };

  config = lib.mkIf cfg.enable {
    packages = [pkgs.zoxide];

    wortel.shell.fish.interactiveShellInit = lib.mkIf cfg.fishIntegration ''
      zoxide init fish | source
    '';
  };
}
