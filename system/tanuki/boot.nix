{
  config,
  pkgs,
  lib,
  ...
}: {
  boot = {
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
        style.wallpapers = lib.mkForce [];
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

    kernelPackages = lib.mkDefault pkgs.linuxPackages_cachyos;
  };

  finit.runlevel = 3;

  hardware = {
    enableRedistributableFirmware = true;
    firmware = [pkgs.linux-firmware];
    cpu.intel.updateMicrocode = true;
  };
  time.timeZone = "America/New_York";
}
