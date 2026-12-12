{
  lib,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    inputs.umbriel.nixosModules.default
    inputs.noctalia-greeter.nixosModules.default
    inputs.noctalia.nixosModules.default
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
    btop
    mission-center
    clapper
    kid3
    nicotine-plus
    qbittorrent
    #- pull from unstable-small because discord loves to break
    (small.discord-canary.override {
      withEquicord = true;
    })
    nordpass
    kdePackages.gwenview
    kitty
    nur.repos.forkprince.helium-nightly
    firefox
    pywalfox-native
    inputs.sonora.packages.${pkgs.stdenv.hostPlatform.system}.default
    easyeffects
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
      passwordless-sync-users = ["percy"];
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
