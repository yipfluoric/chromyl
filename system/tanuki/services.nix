{
  modules,
  lib,
  pkgs,
  ...
}: {
  imports = [
    modules.jellyfin
    modules.btrfs
  ];

  environment.systemPackages = with pkgs; [
    mcontrolcenter
  ];

  services = {
    dbus.packages = with pkgs; [
      mcontrolcenter
    ];
    jellyfin = {
      enable = true;
      openFirewall = true;
      user = "percy";
      hardwareAcceleration = {
        enable = true;
        type = "nvenc";
        device = "/dev/dri/renderD128";
      };
      transcoding = {
        hardwareDecodingCodecs = {
          mpeg2 = true;
          vc1 = true;
          h264 = true;
          vp8 = true;
        };
        hardwareEncodingCodecs.hevc = true;
      };
    };

    #- btrfs service settings
    btrfs.autoScrub.enable = true;

    #- laptop settings

    logind.settings.Login = {
      HandleLidSwitch = "poweroff";
      HandleLidSwitchExternalPower = "lock";
      HandleLidSwitchDocked = "ignore";
    };

    accounts-daemon.enable = true;

    tlp = {
      enable = true;
      pd.enable = true;
    };
    power-profiles-daemon.enable = lib.mkForce false;
    upower.enable = true;
  };

  systemd.oomd = {
    enable = true;
    enableSystemSlice = true;
  };
}
