{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.wortel.programming.git;
in {
  # Maybe look at gitui someday in the future
  # Or maybe an alternative system like:
  # - https://github.com/jj-vcs/jj
  # - https://www.fossil-scm.org/
  # - https://pijul.org/
  #
  # As of lazygit 0.69.0, it comes with a fancier default diff.
  # So delta is no longer necessary.
  options.wortel.programming.git = {
    enable = lib.mkEnableOption "git and lazygit";
  };
  config = lib.mkIf cfg.enable {
    packages = with pkgs; [
      git
      lazygit
    ];

    xdg.config.files."git/config" = {
      generator = lib.generators.toGitINI;
      value = {
        user = {
          name = "wortelworm";
          email = "wortelworm@gmail.com";
        };

        init.defaultBranch = "main";
        pull.rebase = false;

        # See also: https://github.com/jesseduffield/lazygit/issues/4802
        # Not sure why git doesn't enable this by default.
        fetch.prune = true;

        core = {
          # Default compression level, from 1 to 9, with 9 being the slowest
          compression = 9;
          whitespace = "error";
        };

        status = {
          branch = true;
          showStash = true;
        };

        # Forgot to document what this does.
        diff.interHunkContext = 10;
      };
    };

    xdg.config.files."lazygit/config.yml" = {
      generator = lib.generators.toYAML {};
      value = {
        git.autoFetch = false;
        gui = {
          # This weird format is from golang, see
          # https://pkg.go.dev/time#Layout
          timeFormat = "02 Jan 2006";
          shortTimeFormat = "15:04 today";
        };
      };
    };
  };
}
