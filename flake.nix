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
}
