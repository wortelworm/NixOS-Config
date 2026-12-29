{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.wortel.shell.yazi;
in {
  options.wortel.shell.yazi = {
    enable = lib.mkEnableOption "Batteries included terminal file manager";

    fishIntegration = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Adds 'y' function to fish that modifies PWD on yazi exit.";
    };
  };

  config = lib.mkIf cfg.enable {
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

    # TODO's
    # packages = [pkgs.yazi];
    # xdg.config.files. ;
  };
}
