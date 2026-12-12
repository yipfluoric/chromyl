{
  inputs,
  pkgs,
  ...
}: {
  nixpkgs = {
    overlays = [
      (final: prev: {
        small = import inputs.nixpkgs-small {
          inherit (final) config;
          inherit (final.stdenv.hostPlatform) system;
        };
      })
      inputs.rust-overlay.overlays.default
      inputs.nix-cachyos-kernel.overlays.pinned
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

  programs = {
    nix-ld.enable = true;
    tack.enable = true;
  };

  system = {
    stateVersion = "27.05";
    nixos-core.enable = true;
  };
}
