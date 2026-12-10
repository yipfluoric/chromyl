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

  services = {
    nix-daemon = {
      enable = true;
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
  };

  programs = {
    tack.enable = true;
    nix-ld.enable = true;
  };

  system = {
    stateVersion = "27.05";
    nixos-core.enable = true;
  };
}
