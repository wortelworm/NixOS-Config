{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.wortel.shell.yazi;
  tomlGenerate = (pkgs.formats.toml {}).generate;
in {
  # Note that help is available within yazi by pressing <F1> or '~'
  options.wortel.shell.yazi = {
    enable = lib.mkEnableOption "Batteries included terminal file manager";

    fishIntegration = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Adds 'y' function to fish that modifies PWD on yazi exit.";
    };
  };

  config = lib.mkIf cfg.enable {
    packages = [pkgs.yazi];

    # Copied from https://yazi-rs.github.io/docs/quick-start/#shell-wrapper
    wortel.shell.fish.interactiveShellInit = lib.mkIf cfg.fishIntegration ''
      function y
      	set tmp (mktemp -t "yazi-cwd.XXXXXX")
      	command yazi $argv --cwd-file="$tmp"
      	if read -z cwd < "$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
      		builtin cd -- "$cwd"
      	end
      	command rm -f -- "$tmp"
      end
    '';

    xdg.config.files = let
      theme = {
        name = "tokyo-night";
        package = pkgs.fetchFromGitHub {
          owner = "BennyOe";
          repo = "tokyo-night.yazi";
          rev = "8e6296f14daff24151c736ebd0b9b6cd89b02b03";
          hash = "sha256-LArhRteD7OQRBguV1n13gb5jkl90sOxShkDzgEf3PA0=";
        };
      };
      plugins = with pkgs.yaziPlugins; {
        # Zoxide integration is built-in.
        full-border = full-border;
        git = git;
        starship = starship;

        # Not really used:
        # diff = diff;
        # ouch = ouch;
        # mount = mount;
      };
      pluginsWithInit = ["full-border" "git" "starship"];

      settings = {
        # Make the git plugin work
        plugin = {
          prepend_fetchers = [
            {
              group = "git";
              url = "*";
              run = "git";
            }
            {
              group = "git";
              url = "*/";
              run = "git";
            }
          ];
        };
      };
    in
      {
        "yazi/theme.toml" = {
          generator = tomlGenerate "yazi-theme.toml";
          value = {
            flavor.dark = theme.name;
          };
        };
        "yazi/flavors/${theme.name}.yazi".source = theme.package;

        "yazi/yazi.toml" = {
          generator = tomlGenerate "yazi-yazi.toml";
          value = settings;
        };

        "yazi/init.lua".text = lib.concatStringsSep "\n" (map (name: "require(\"${name}\"):setup()") pluginsWithInit);
      }
      // (lib.mapAttrs' (
          name: value:
            lib.nameValuePair "yazi/plugins/${name}.yazi" {source = value;}
        )
        plugins);
  };
}
