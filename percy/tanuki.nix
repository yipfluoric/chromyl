{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    inputs.sonora.homeModules.default
    inputs.chaotic.homeModules.default
    ./programs/tanuki.nix
    ./shell.nix
  ];
  home = {
    stateVersion = "27.05";
    packages = with pkgs; [
      btop
      mission-center
      clapper
      kid3
      nicotine-plus
      qbittorrent
      vesktop
      nordpass
      kdePackages.gwenview
    ];
  };

  services.easyeffects.enable = true;

  programs.sonora.enable = true;
  chaotic.qhostty = {
    enable = true;
    systemd.enable = true;
  };
}
