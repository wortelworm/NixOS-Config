{
  # Default settings per lsp.
  # These settings are the same for helix and zed,
  # so they are here for deduplications.
  nixd = {
    formatting.command = ["alejandra"];
    options = {
      # TODO: make this somehow hostname independent.
      nixos.expr = "(builtins.getFlake (builtins.toString ./.)).nixosConfigurations.wortelworm5.options";
      home-manager.expr = "(builtins.getFlake (builtins.toString ./.)).nixosConfigurations.wortelworm5.options.home-manager.users.type.getSubOptions []";
      hjem.expr = "(builtins.getFlake (builtins.toString ./.)).nixosConfigurations.wortelworm5.options.hjem.users.type.getSubOptions []";
    };
  };
  rust-analyzer = {
    check.command = "clippy";
  };
  tinymist = {
    preview.background = {
      enabled = true;
      args = ["--invert-colors=never" "--open"];
    };
  };
}
