{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.wortel.shell.starship;
  tomlGenerate = (pkgs.formats.toml {}).generate;
in {
  options.wortel.shell.starship = {
    enable = lib.mkEnableOption "shell prompt aware of every language";

    fishIntegration = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Make starship the prompt for fish.";
    };
  };

  config = lib.mkIf cfg.enable {
    packages = [pkgs.starship];

    # Copied from https://starship.rs/guide/
    wortel.shell.fish.interactiveShellInit = lib.mkIf cfg.fishIntegration ''
      starship init fish | source
    '';

    # TODO: should move config file to starship/config.toml
    xdg.config.files."starship.toml" = let
      preset-names = ["bracketed-segments" "nerd-font-symbols"];
      preset-contents = map (n: fromTOML (builtins.readFile "${pkgs.starship}/share/starship/presets/${n}.toml")) preset-names;
    in {
      generator = tomlGenerate "starship.toml";
      value = lib.foldr lib.recursiveUpdate {} preset-contents;
    };
  };
}
