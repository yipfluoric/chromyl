{
  inputs,
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./programs/tanuki.nix
    ./configs.nix
    ./theming.nix
  ];

  xdg.directories.enable = true;
  environment = {
    systemPackages = with pkgs; [
      sbctl
      android-tools
      microfetch
      jq
      python3
      micro
    ];

    #- undeclare the declared
    defaultPackages = lib.mkForce [];
  };

  hjem.users.percy.packages = with pkgs; [
    #- browsers
    nur.repos.forkprince.helium-nightly
    firefox
    pywalfox-native

    #- utilities
    inputs.beer.packages.${pkgs.stdenv.hostPlatform.system}.default
    nordpass
    btop
    mission-center
    kid3
    nicotine-plus
    qbittorrent

    #- media
    inputs.sonora.packages.${pkgs.stdenv.hostPlatform.system}.default
    clapper
    (small.discord-canary.override {
      withEquicord = true;
    })
    easyeffects

    #- editors
    zed-editor-fhs
    nil
    nixd
    alejandra
  ];

  programs = {
    #- compositor & shell
    umbriel.enable = true;
    noctalia = {
      enable = true;
      systemd.enable = true;
      recommendedServices.enable = true;
    };

    #- programs
    gpu-screen-recorder.enable = true;
    kdeconnect.enable = true;
    zoom-us.enable = true;
  };

  documentation.man.cache.enable = false;

  services = {
    displayManager.noctalia-greeter = {
      enable = true;
      passwordlessSyncUsers = ["percy"];
      settings = {
        appearance = {
          scheme = "Synced";
          hide_logo = true;
        };
        cursor = {
          theme = "Posy_Cursor_Black";
          size = 48;
          path = "${pkgs.posy-cursors}/share/icons";
        };
        keyboard = {
          layout = "us";
        };
      };
    };

    oo7.enable = true;
  };
}
