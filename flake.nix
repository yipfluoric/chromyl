{
  description = "";
  outputs = {self, ...} @ args: let
    inputs = (import ./.tack) {overrides = args.tackOverrides or {};};
  in {
    nixosConfigurations = {
      tanuki = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {inherit inputs;};
        modules = [
          #- important modules
          inputs.nur.modules.nixos.default
          inputs.sops-nix.nixosModules.default

          inputs.nixos-core.nixosModules.default
          inputs.hjem.nixosModules.default

          ./system/tanuki.nix
        ];
      };
    };
  };

  #- pulls from this before update/install
  #-- technically insecure, but less annoying
  nixConfig = {
    extra-substituters = [
      "https://cache.manic.systems"
      "https://nix-community.cachix.org"
      "https://umbriel.cachix.org"
      "https://noctalia.cachix.org"
      "https://cache.nixos-cuda.org"
      "https://cache.flox.dev"
    ];
    extra-trusted-public-keys = [
      "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="
    ];
  };
}
