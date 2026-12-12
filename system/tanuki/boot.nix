{
  config,
  pkgs,
  lib,
  ...
}: {
  boot = {
    tmp = {
      useTmpfs = true;
      tmpfsSize = "50%";
    };
    initrd = {
      availableKernelModules = [
        "xhci_pci"
        "ehci_pci"
        "ahci"
        "usbhid"
        "usb_storage"
        "sd_mod"
        "sr_mod"
        "rtsx_pci_sdmmc"
      ];
    };
    extraModulePackages = [config.boot.kernelPackages.msi-ec];
    kernelParams = [
      #- insecure, but pc is old so needed
      "nowatchdog"
      "mitigations=off"
      "tsc=reliable"
      "clocksource=tsc"
      "pcie_aspm.policy=performance"
      "intel_pstate=active"
      "intel_iommu=on"
      "overlay.index=off"
      "ec_sys.write_support=1"
      "quiet"
      "splash"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
    ];

    kernelModules = [
      "kvm-intel"
      "ec_sys"
      "ntsync"
      "msi-ec"
    ];

    consoleLogLevel = 3;
    plymouth = {
      enable = true;
      font = "${pkgs.maple-mono.NF-CN-unhinted}/share/fonts/truetype/MapleMono-NF-CN-Regular.ttf";
      extraConfig = ''
        [Daemon]
        DeviceScale=an-integer-scaling-factor
      '';
    };

    loader = {
      timeout = 5;
      limine = {
        enable = true;
        style = {
          wallpapers = lib.mkForce [];
          interface = {
            resolution = "max";
            helpHidden = true;
            branding = "Limine Bootloader";
          };
          graphicalTerminal = {
            font.scale = "2x2";
            # don't have any margin around the background colour
            margin = -1;
            marginGradient = -1;
            # darken the wallpapers
            background = "33080808";
            foreground = "B9C1D6";
          };
        };
        secureBoot = {
          enable = true;
          autoGenerateKeys = true;
          autoEnrollKeys = {
            enable = true;
            extraArgs = [
              "--microsoft"
              "--firmware-builtin"
            ];
          };
        };
      };
      efi.canTouchEfiVariables = true;
    };

    zswap = {
      enable = true;
      maxPoolPercent = 50;
      shrinkerEnabled = true;
      compressor = "zstd";
      acceptThresholdPercent = 90;
    };
    #- unstable-small always compiles kernels. get kernels earlier essentially
    kernelPackages = lib.mkDefault pkgs.small.linuxPackages_latest;
  };
  specialisation = {
    testing.configuration = {boot.kernelPackages = pkgs.small.linuxPackages_testing;};
  };
  hardware.enableRedistributableFirmware = true;
  time.timeZone = "America/New_York";
}
