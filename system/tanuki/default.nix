{
  imports = [
    ./boot.nix
    ./filesystems.nix
    ./graphics.nix
    ./security.nix
    ./services.nix
  ];

  hardware.cpu.intel.updateMicrocode = true;
  networking.hostName = "tanuki";
}
