{
  lib,
  pkgs,
  inputs,
  ...
}: {
  imports =  [
    inputs.umbriel.nixosModules.default
    inputs.noctalia-greeter.nixosModules.default
    inputs.community-modules.hjemModules.noctalia
    ./programs/tanuki.nix
    ./theming.nix
  ];

  xdg.directories.enable = true;
  environment = {
    systemPackages = with pkgs; [
      sbctl
      jq
      python3
    ];

    #- undeclare the declared
    defaultPackages = lib.mkForce [];
  };
  hjem.users.percy = {
    packages = with pkgs; [
      #- utilites
      btop
      mission-center
      clapper
      kid3
      kdePackages.gwenview
      microfetch
      android-tools
      qhostty_git

      #- internet
      nicotine-plus
      qbittorrent
      vesktop
      nordpass
      sonora
      librewolf
      nur.repos.forkprince.helium-nightly

      #- editors
      micro
      gram
      nil
      nixd
      alejandra

      #- gram extension tools
      clang
      rustup
    ];
  };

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
