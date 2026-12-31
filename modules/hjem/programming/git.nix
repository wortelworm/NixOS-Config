{
  config,
  lib,
  ...
}: let
  cfg = config.wortel.programming;
in {
  options.wortel.programming = {
    git = lib.mkEnableOption "TODO";
    lazygit = lib.mkEnableOption "TODO";
  };
  config = {
  };
}
