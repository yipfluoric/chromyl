{
  description = "";
  inputs = {
    #- core
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    finix.url = "github:finix-community/finix";

    community-modules.url = "github:finix-community/community-modules";

    nixos-core = {
      url = "github:manic-systems/nixos-core";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hjem.follows = "hjem-rum/hjem";

    hjem-rum = {
      url = "github:snugnug/hjem-rum";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    #- desktop
    umbriel.url = "github:noctalia-dev/umbriel/cachix";

    noctalia.url = "github:noctalia-dev/noctalia/cachix";

    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter/cachix";

    #- user packages
    luciole.url = "github:noctalia-dev/luciole/cachix";

    sonora = {
      url = "github:sonorahq/sonora/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    qtengine = {
      url = "github:kossLAN/qtengine";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mocktail = {
      url = "git+https://github.com/komaruworld/mocktail?submodules=1&ref=vr";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  # `tack init` populates ./.tack with your pins
  outputs = {
    self,
    nixpkgs,
    finix,
    nur,
    chaotic,
    sops-nix,
    nixos-core,
    hjem,
    hjem-rum,
    ...
  } @ inputs: let
    pkgs = import nixpkgs {
      system = "x86_64-linux";
    };
  in {
    nixosConfigurations = {
      tanuki = finix.lib.finixSystem {
        inherit (pkgs) lib;
        system = "x86_64-linux";
        specialArgs = {inherit inputs;};
        modules = [
          #- important modules
          {nixpkgs.pkgs = pkgs;}

          nur.modules.nixos.default
          chaotic.nixosModules.default
          nixos-core.nixosModules.default

          sops-nix.finixModules.sops
          hjem.finixModules.default
          {
            hjem = {
              extraModules = [
                inputs.hjem-rum.hjemModules.default
              ];
              users.percy = {
                enable = true;
                directory = "/home/percy";
                user = "percy";
              };
              clobberByDefault = true;
            };
          }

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
      "https://nyx-cache.chaotic.cx"
    ];
    extra-trusted-public-keys = [
      "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="
      "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
    ];
  };
}
