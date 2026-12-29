{
  config,
  lib,
  ...
}: let
  cfg = config.wortel.shell;
in {
  options.wortel.shell = {
    enable = lib.mkEnableOption "default set of shell programs and configuration";
  };

  imports = [
    ./carapace.nix
    ./fish.nix
    ./funs.nix
    ./starship.nix
    ./yazi.nix
    ./zoxide.nix
  ];

  config.wortel.shell = lib.mkIf cfg.enable {
    carapace.enable = true;
    fish.enable = true;
    funs.enable = true;
    starship.enable = true;
    yazi.enable = true;
    zoxide.enable = true;
  };
}
