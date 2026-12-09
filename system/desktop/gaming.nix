{
  config,
  pkgs,
  ...
}: {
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
