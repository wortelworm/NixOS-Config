{
  description = "Nixos config flake";

  inputs = {
    nixos.url = "github:nixos/nixpkgs/nixos-unstable";

    hjem = {
      url = "github:feel-co/hjem";
      inputs.nixpkgs.follows = "nixos";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixos";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixos";
    };
  };

  outputs = {nixos, ...} @ inputs: let
    system = "x86_64-linux";
    hosts = [
      "wortelworm5"
      "nixos-testing"
    ];

    additionalCache = {
      nix.settings = {
        # Note: the nix-community cache does not contain nvidia-x11 package...
      };
    };

    hostToSystem = hostname: {
      name = hostname;
      value = nixos.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs;
        };
        modules = [
          # note: the order might matter
          additionalCache

          ./hosts/${hostname}/configuration.nix
        ];
      };
    };
  in {
    nixosConfigurations = builtins.listToAttrs (
      map hostToSystem hosts
    );
  };
}
