{...}: {
  # No longer used:
  # neovim via nixvim
  # vscode
  imports = [
    ./helix.nix
    ./zed.nix
  ];
}
