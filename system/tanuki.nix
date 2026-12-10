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
    sysklogd
    # WARN: Either import and enable this or any login manager, if you don't you
    # will be left with an unbootable generation.
    getty
    greetd
    seatd
    chrony
    nftables
  ];

  services = {
    sysklogd.enable = true;

    dbus.enable = true;

    seatd.enable = true;

    chrony.enable = true;

    nftables.enable = true;
  };
}
