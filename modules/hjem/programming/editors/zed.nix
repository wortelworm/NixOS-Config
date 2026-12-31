{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.wortel.programming.editors.zed;
  languages = config.wortel.programming.languages;
in {
  # TODO:
  # check what is possible with typst again
  # Highlight TODO's (see https://github.com/zed-industries/extensions/issues/523)
  options.wortel.programming.editors.zed = lib.mkEnableOption "fast, native IDE";

  config = lib.mkIf cfg {
    packages = with pkgs; [zed-editor];

    # Currently zed/tasks.json is not needed to configure.

    xdg.config.files."zed/settings.json" = {
      # We want to temporarily be able to change settings in zed.
      # So instead of read-only symlink we make a copy.

      generator = lib.generators.toJSON {};
      value = {
        disable_ai = true;
        calls.mute_on_join = true;

        project_panel.dock = "left";
        git_panel.dock = "left";

        # TODO: can there be a keyboard shortcut for this??
        inlay_hints.enabled = true;

        terminal = {
          # This font is already installed somwhere in a nixos module.
          # It is patched so that starship works.
          # Note that the buffer font already has ligatures.
          font_family = "JetBrainsMono Nerd Font";
          shell.program = "fish";
        };

        icon_theme = "Material Icon Theme";
        auto_install_extensions = {
          material-icon-theme = true;
          nix = lib.mkIf languages.nix true;

          # Rust is builtin
        };
        languages.Nix = lib.mkIf languages.nix {
          language_servers = ["nixd" "!nil"];
          format_on_save = "on";
        };
        # We must set the binary path of everything so that zed won't try to download it itself.
        # Elf's downloaded by zed is horribly insecure, and won't even run on NixOS anyways.
        lsp = {
          # TODO: double check which additional lsp's are auto-downloaded by zed.
          # package-version-server = {
          #   binary.path = lib.getExe pkgs.package-version-server;
          # };
          nixd = lib.mkIf languages.nix {
            binary.path = lib.getExe pkgs.nixd;
            settings = (import ./common-lsp-config.nix).nixd;
          };
          rust-analyzer = lib.mkIf languages.rust {
            # This should be installed by rustup,
            # to match the way helix works.
            binary.path = "rust-analyzer";
            settings = (import ./common-lsp-config.nix).rust-analyzer;
          };
          ruff = lib.mkIf languages.python {
            binary = {
              path = lib.getExe pkgs.ruff;
              arguments = ["server"];
            };
          };
          clangd = lib.mkIf languages.cpp {
            binary.path = lib.getExe' pkgs.clang-tools "clangd";
          };
        };

        # See also: https://zed.dev/docs/debugger#customizing-debug-adapters
        dap = {
          CodeLLDB = lib.mkIf (languages.rust || languages.cpp) {
            binary = "${pkgs.vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb";

            # No clue what that --wait-for-debugger flag is for.
            args = [];
          };
        };
      };
    };

    # The 'value' of hjem is too strict, it won't allow the top level type to be an array.
    # So instead we call toJSON ourselves.
    xdg.config.files."zed/debug.json".text =
      builtins.toJSON
      (lib.optional languages.cpp {
        label = "Debug single file C++ program";
        build = {
          "command" = "g++";
          "args" = ["$ZED_FILE" "-g"];
        };
        program = "a.out";
        request = "launch";
        adapter = "CodeLLDB";
      });

    xdg.config.files."zed/snippets/c++.json".text = lib.mkIf languages.cpp (
      builtins.toJSON {
        "C++ main template" = {
          prefix = "comp";
          description = "C++ competative programming template";
          body = lib.strings.splitString "\n" ''
            #include <bits/stdc++.h>
            using namespace std;

            #define loop(i, n) for(int i = 0; i < n; i++)
            #define all(x) x.begin(), x.end()
            typedef long long ll;
            typedef pair<int, int> ii;
            typedef vector<int> vi;
            typedef vector<ii> vii;
            typedef vector<vi> vvi;

            signed main() {
                $0
            }
          '';
        };
      }
    );
  };
}
