{
  inputs,
  pkgs,
  ...
}: {
  home.packages = with pkgs; [
    mangohud
    mangojuice

    #- vr
    unstable.wayvr #- from cuda cache
    cage
    xwayland-satellite
    bs-manager

    #- launchers, mod managers, emulators
    pcsx2
    shadps4
    shadps4-qtlauncher
    gale
    faugus-launcher
    nur.repos.forkprince.hyprism
    inputs.mocktail.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  #- vr shenanigans
  xdg.configFile."openvr/openvrpaths.vrpath".text = let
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
}
