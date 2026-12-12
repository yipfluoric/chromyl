{inputs, ...}: {
  imports = [
    ./desktop/tanuki.nix
    ./tanuki
    ./devices.nix
    ./ncro.nix
    ./nix.nix
    ./optimizations.nix
    ./services.nix
    ./shell.nix
  ];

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
