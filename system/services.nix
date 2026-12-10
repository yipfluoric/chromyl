{modules, pkgs, ...}: {
  imports = [
    modules.fwupd
  ];
  services = {
    fwupd.enable = true;

    #- optimizations
    ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos_git;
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
