{
  inputs,
  pkgs,
  ...
}: {
  nixpkgs = {
    overlays = [
      (final: prev: {
        unstable = import inputs.nixpkgs-small {
          inherit (final) config;
          inherit (final.stdenv.hostPlatform) system;
        };
      })
    ];
    hostPlatform = "x86_64-linux";
    config.allowUnfree = true;
  };

  nix = {
    package = pkgs.nixVersions.latest;
    channel.enable = false;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      allowed-users = ["@wheel"];
      trusted-users = ["@wheel"];
      accept-flake-config = true;
    };
  };

  programs.nix-ld.enable = true;

  system = {
    stateVersion = "27.05";
    nixos-core.enable = true;
  };
}
