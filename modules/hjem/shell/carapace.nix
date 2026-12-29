{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.wortel.shell.carapace;
in {
  options.wortel.shell.carapace = {
    enable = lib.mkEnableOption "completions for many commands";

    fishIntegration = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Configure fish to use carapace";
    };
  };

  config = lib.mkIf cfg.enable {
    packages = [pkgs.carapace];

    # See also https://carapace-sh.github.io/carapace-bin/setup.html
    # TODO: should I use carapace bridge or nah?
    wortel.shell.fish.interactiveShellInit = lib.mkIf cfg.fishIntegration ''
      carapace _carapace | source
    '';
  };
}
