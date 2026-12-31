{
  config,
  lib,
  ...
}: let
  cfg = config.wortel.shell;
in {
  # Programs that are not included but could be useful:
  # - xh
  # - dua
  # - zellij
  options.wortel.shell = {
    enable = lib.mkEnableOption "default set of shell programs and configuration";
  };

  imports = [
    ./carapace.nix
    ./fish.nix
    ./funs.nix
    ./nushell
    ./starship.nix
    ./yazi.nix
    ./zoxide.nix
  ];

  config.wortel.shell = lib.mkIf cfg.enable (lib.mkDefault {
    carapace.enable = true;
    fish.enable = true;
    funs.enable = true;
    nushell.enable = true;
    starship.enable = true;
    yazi.enable = true;
    zoxide.enable = true;
  });
}
