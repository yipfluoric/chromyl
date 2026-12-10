{
  inputs,
  pkgs,
  ...
}: {
  nixpkgs = {
    overlays = [
      inputs.sonora.overlays.default
    ];
    hostPlatform = "x86_64-linux";
    config.allowUnfree = true;
  };

  nix = {
    package = pkgs.nix_git;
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
