{
  config,
  inputs,
  pkgs,
  ...
}: {
  hjem.users.percy = {
    packages = with pkgs; [
      mangohud_git
      mangojuice
      protonplus

      #- vr
      wayvr
      cage
      xwayland-satellite
      bs-manager

      #- launchers, mod managers, emulators
      pcsx2_git
      shadps4_git
      shadps4-qtlauncher
      gale
      faugus-launcher
      nur.repos.forkprince.hyprism
      inputs.mocktail.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    #- vr shenanigans
    xdg.config.files."openvr/openvrpaths.vrpath".text = let
      steam = "$XDG_DATA_HOME/Steam";
    in
      builtins.toJSON {
        version = 1;
        jsonid = "vrpathreg";

        external_drivers = null;
        config = ["${steam}/config"];

        log = ["${steam}/logs"];

        runtime = [
          "${pkgs.xrizer}/lib/xrizer"
        ];
      };
  };
  programs = {
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;

      #- add steam modding + fixes with vr
      package = pkgs.steamWithMillennium.override {
        extraProfile = ''
          # Allows Monado/WiVRn to be used
          export PRESSURE_VESSEL_IMPORT_OPENXR_1_RUNTIMES=1
          # Fixes timezones on VRChat
          unset TZ
        '';
      };
      extraPackages = with pkgs; [mangohud];
      extraCompatPackages = with pkgs; [
        proton-cachyos-bin_edge
        proton-ge-bin_edge
        nur.repos.forkprince.proton-ge-rtsp-bin
      ];
    };
    gamescope = {
      enable = true;
      package = pkgs.gamescope_git;
    };
  };

  services.wivrn = {
    enable = true;
    openFirewall = true;
    autoStart = true;
    steam = {
      package = config.programs.steam.package;
      importOXRRuntimes = true;
    };
  };
}
