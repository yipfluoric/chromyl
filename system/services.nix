{pkgs, ...}: {
  services = {
    #- misc

    envfs.enable = true;

    fwupd.enable = true;

    kmscon = {
      enable = true;
      config = {
        libseat = false;
        hwaccel = true;
      };
    };

    #- optimizations
    ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos;
    };

    scx-loader = {
      enable = true;
      config.default_sched = "scx_cake";
    };

    lact.enable = true; #- powermizer mostly. nvidia settings still bad.

    #- misc
    nordvpn.enable = true;

    #- printing
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    printing = {
      enable = true;
      drivers = with pkgs; [
        cups-filters
        cups-browsed
      ];
    };

    ipp-usb.enable = true;
  };
}
