{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.wortel.shell.fish;
in {
  # Important (default) keybinds:
  # ctrl+shift+g: in kitty, pipe output of last command in pager
  # ctrl+e: complete using history
  # ...
  #
  # The only completions missing are the manpage completions in theory.
  options.wortel.shell.fish = {
    enable = lib.mkEnableOption "batteries included shell";

    interactiveShellInit = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = ''
        Fish script called during interactive shell initialisation.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    packages = [pkgs.fish];

    xdg.config.files."fish/config.fish".text = let
      abbrs = {
        j = "just";
        g = "lazygit";
        l = "ls -la";
        cr = "cargo run";
      };

      functions = ''
        function h --wraps z
          z $argv
          hx
        end
        function zg --wraps z
          z $argv
          lazygit
        end
        function zs --wraps z
          z $argv
          ns
        end
        function ns --wraps nix-shell
          nix-shell --command 'fish' $argv
        end
        function locate --wraps which
          set -l file (which $argv)
          and readlink -f $file
        end
      '';

      remove_greeting = "set -x fish_greeting";

      # Everything I define is only realy needed in interactive mode
      interactive_check = "status is-interactive; or return";
    in ''
      ${remove_greeting}
      ${interactive_check}
      ${builtins.concatStringsSep "\n" (
        lib.attrsets.mapAttrsToList (
          name: value: "abbr --add ${name} ${value}"
        )
        abbrs
      )}
      ${functions}
      ${cfg.interactiveShellInit}
    '';
  };
}
