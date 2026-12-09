{
  pkgs,
  inputs,
  ...
}: {
  imports = [
    ./desktop/tanuki.nix
    ./tanuki
    ./devices.nix
    ./nix.nix
    ./optimizations.nix
    ./services.nix
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {inherit inputs;};
    users.percy = ../percy/tanuki.nix;
    backupCommand = "${pkgs.trash-cli}/bin/trash";
  };
}
