{
  lib,
  pkgs,
  ...
}: {
  boot = {
    blacklistedKernelModules = [
      "iTCO_wdt"
      "sp5100_tco"
      "wdat_wdt"
    ];
    extraModprobeConfig = "options snd_hda_intel power_save=0";
    kernel.sysctl = {
      "vm.swappiness" = 10;
      "vm.vfs_cache_pressure" = 50;
      "vm.dirty_ratio" = 15;
      "vm.page-cluster" = 0;
      "vm.dirty_background_ratio" = 5;
      "kernel.nmi_watchdog" = 0;
      "kernel.unprivileged_userns_clone" = 1;
      "kernel.printk" = "3 3 3 3";
      "net.core.netdev_max_backlog" = 4096;
      "fs.file-max" = 2097152;
      "kernel.sysrq" = 1;
    };
  };
  services = {
    udev.extraRules = ''
      #- sata active link power management
      ACTION=="add", SUBSYSTEM=="scsi_host", KERNEL=="host*", \
          ATTR{link_power_management_supported}=="1", \
          ATTR{link_power_management_policy}=="*", \
          ATTR{link_power_management_policy}="max_performance"

      #- io scheduler changes
      #-- hdd
      ACTION=="add|change", KERNEL=="sd[a-z]*", ATTR{queue/rotational}=="1", \
          ATTR{queue/scheduler}="bfq"

      #-- ssd
      ACTION=="add|change", KERNEL=="sd[a-z]*|mmcblk[0-9]*", ATTR{queue/rotational}=="0", \
          ATTR{queue/scheduler}="mq-deadline"

      #-- nvme ssd
      ACTION=="add|change", KERNEL=="nvme[0-9]*", ATTR{queue/rotational}=="0", \
          ATTR{queue/scheduler}="none"

      #- writeback limits
      #-- removable disks
      ACTION=="add|change", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", ATTR{removable}=="1", \
          ATTR{bdi/strict_limit}="1", ATTR{bdi/max_bytes}="268435456"

      #-- external hhds
      ACTION=="add|change", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", KERNEL=="sd[a-z]*", \
          ATTR{queue/rotational}=="1", ATTR{bdi/strict_limit}="1", ATTR{bdi/max_bytes}="268435456"

      #-- sdcards and eMMC
      ACTION=="add|change", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", KERNEL=="mmcblk[0-9]*", \
          ATTR{bdi/strict_limit}="1", ATTR{bdi/max_bytes}="268435456"

      #-- flash drives
      ACTION=="add|change", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", ENV{ID_BUS}=="usb", \
          ATTR{bdi/strict_limit}="1", ATTR{bdi/max_bytes}="16777216"

      #- no hdparm on usb devices
      ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", \
          ENV{ID_USB_DRIVER}=="", \
          ENV{ID_BUS}=="ata", RUN+="${lib.getExe pkgs.hdparm} -B 254 -S 0 /dev/%k"

      #- enable runtime pm for nvidia on drive bind
      ACTION=="add|bind", SUBSYSTEM=="pci", DRIVERS=="nvidia", \
          ATTR{vendor}=="0x10de", ATTR{class}=="0x03[0-9]*", \
          TEST=="power/control", ATTR{power/control}="auto"

      #- disable runtime pm for nvidia on drive unbind
      ACTION=="remove|unbind", SUBSYSTEM=="pci", DRIVERS=="nvidia", \
          ATTR{vendor}=="0x10de", ATTR{class}=="0x03[0-9]*", \
          TEST=="power/control", ATTR{power/control}="on"

      #- audio latency
      DEVPATH=="/devices/virtual/misc/cpu_dma_latency", OWNER="root", GROUP="audio", MODE="0660"
      KERNEL=="rtc0", GROUP="audio"
      KERNEL=="hpet", GROUP="audio"
    '';
  };
  systemd = {
    slices.system = {
      overrideStrategy = "asDropin";
      sliceConfig.ManagedOOMSwap = "kill";
    };

    user.slices.session = {
      overrideStrategy = "asDropin";
      sliceConfig.ManagedOOMPreference = "omit";
    };
  };
  security.pam.loginLimits = [
    {
      domain = "@audio";
      type = "-";
      item = "rtprio";
      value = "99";
    }
    {
      domain = "@audio";
      type = "-";
      item = "nice";
      value = "-11";
    }
    {
      domain = "@users";
      item = "rtprio";
      type = "-";
      value = 1;
    }
  ];
}
