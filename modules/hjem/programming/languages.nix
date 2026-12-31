{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.wortel.programming.languages;
  inherit (lib) optional optionals;
in {
  # TODO: rust cargo.toml completions, should taplo be used?
  options.wortel.programming.languages = {
    nix = lib.mkEnableOption "nix support through nixd and alejandra";
    rust = lib.mkEnableOption "rust through rustup";
    typst = lib.mkEnableOption "typst with tinymist and harper";
    python = lib.mkEnableOption "sigh";
    cpp = lib.mkEnableOption "gcc as compiler and clangd as lsp??";

    # Unused options:
    # bacon no longer with rust
    # haskell (with ghc, cabal-install, hlint)
    # beam (with elixir, gleam, erlang)
    # mono or dotnot
  };
  config = {
    packages = with pkgs;
      (optional cfg.rust rustup)
      ++ (optional cfg.nix alejandra)
      ++ (optionals cfg.typst [typst harper])
      ++ (optional cfg.python python3)
      ++ (optional cfg.cpp gcc);
  };
}
