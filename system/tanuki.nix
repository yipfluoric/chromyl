{
  config,
  modules,
  pkgs,
  inputs,
  ...
}: {
  imports = with modules; [
    ./desktop/tanuki.nix
    ./tanuki
    ./devices.nix
    ./nix.nix
    ./optimizations.nix
    ./services.nix
    nix-daemon
    openssh
    sysklogd
    limine
    sudo
    polkit
    # WARN: Either import and enable this or any login manager, if you don't you
    # will be left with an unbootable generation.
    getty
    bash
    dhcpcd
    iwd
    labwc
    greetd
  ];

  services = { 
    sysklogd.enable = true;
    
    dbus.enable = true;
    
    seatd.enable = true;
  };
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {inherit inputs;};
    users.percy = ../percy/tanuki.nix;
    backupCommand = "${pkgs.trash-cli}/bin/trash";
  };
}
