{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.wortel.programming.editors.helix;
  languages = config.wortel.programming.languages;
  tomlGenerate = (pkgs.formats.toml {}).generate;
  inherit (lib) optional;
in {
  options.wortel.programming.editors.helix = lib.mkEnableOption "batteries included terminal text editor";

  config = lib.mkIf cfg {
    xdg.config.files."helix/config.toml" = {
      generator = tomlGenerate "helix-config.toml";
      value = {
        theme = "onedarker";
        editor = {
          line-number = "relative";
          soft-wrap.enable = true;

          # Not enabled by default, but if I need it this is better value.
          auto-save.after-delay.timeout = 100;

          cursor-shape = {
            # Why isn't this the default?
            insert = "bar";
            normal = "block";
            select = "underline";
          };

          lsp = {
            # I like manually enabling lsp for when I need it,
            # so that rust-analyzer doesn't start automatically if I don't need it.
            enable = false;
            display-inlay-hints = true;
          };
        };
        keys.normal = {
          "C-S-i" = ":format";
          # TODO: This is a bit of a workaround.
          # Would be nicer if these two actions could be done in one keybind.
          "C-j" = [":toggle-option lsp.enable"];
          "C-S-j" = ":lsp-restart";

          "C-S-k" = ":toggle-option lsp.display-inline-hints";
          "C-S-a" = ":toggle-option auto-save.after-delay.enable";
          "C-S-m" = '':lsp-workspace-command tinymist.pinMain "%sh{readlink -f %{buffer_name}}"'';
        };
      };
    };
    xdg.config.files."helix/languages.toml" = {
      generator = tomlGenerate "helix-config.toml";
      value = {
        language =
          (optional languages.nix {
            name = "nix";
            language-servers = ["nixd"];
            auto-format = true;
            # TODO: should I disable the default formatter??
          })
          ++ (optional languages.typst {
            name = "typst";
            language-servers = ["tinymist" "harper"];
          });
        language-server = {
          nixd = lib.mkIf languages.nix {
            command = "nixd";
            # TODO: document what this option actually does.
            # Would I need to enable it on zed's side as well?
            args = ["--semantic-tokens=true"];
            config.nixd = (import ./common-lsp-config.nix).nixd;
          };
          harper-ls = lib.mkIf languages.nix {
            command = "harper-ls";
            args = ["--stdio"];
          };
          rust-analyzer = lib.mkIf languages.rust {
            config = (import ./common-lsp-config.nix).rust-analyzer;
          };
          tinymist = lib.mkIf languages.typst {
            config = (import ./common-lsp-config.nix).tinymist;
          };
        };
      };
    };

    # TODO: configure environment variable EDITOR and/or VISUAL here,
    # used by lazygit and yazi for example.
    packages = let
      p = pkgs.helix;
      extra = with pkgs;
        (optional languages.nix nixd)
        ++ (optional languages.typst tinymist)
        ++ (optional languages.python ty);
    in [
      (pkgs.symlinkJoin {
        name = "helix-wrapped-${lib.getVersion p}";
        paths = [p];
        preferLocalBuild = true;
        nativeBuildInputs = [pkgs.makeWrapper];
        postBuild = ''
          wrapProgram $out/bin/hx \
            --suffix PATH : ${lib.makeBinPath extra}
        '';
      })
    ];
  };
}
