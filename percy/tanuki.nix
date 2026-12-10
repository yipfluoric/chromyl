{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    inputs.sonora.homeModules.default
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
      #- pull from unstable-small because discord loves to break
      (unstable.discord-canary.override {
        withEquicord = true;
      })
      nordpass
      kdePackages.gwenview
      kitty
    ];
  };

  services.easyeffects.enable = true;

  programs = {
    sonora.enable = true;
  };
}
