{
  imports = [
    ./boot.nix
    ./filesystems.nix
    ./graphics.nix
    ./security.nix
    ./services.nix
  ];

  networking.hostName = "tanuki";
}
