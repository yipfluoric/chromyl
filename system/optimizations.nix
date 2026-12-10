{
  lib,
  pkgs,
  ...
}: let
  pciLatencyScript = pkgs.writeShellScript "pci-latency" ''
      if [ "$(id -u)" -ne 0 ]; then
        echo "Error: This script must be run with root privileges." >&2
        exit 1
      fi

    ${pkgs.pciutils}/bin/setpci -v -s '*:*' latency_timer=20
    ${pkgs.pciutils}/bin/setpci -v -s '0:0' latency_timer=0
    ${pkgs.pciutils}/bin/setpci -v -d "*:*:04xx" latency_timer=80
  '';

  audioPmCtl = pkgs.writeShellApplication {
    name = "audio-pm-ctl";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.gnugrep
    ];
    inheritPath = false;
    bashOptions = [];
    text = ''
      declare -r PARAM=/sys/module/snd_hda_intel/parameters/power_save
      declare -r STATE=/run/udev/snd-hda-intel-powersave

      save() {
          local cur
          cur="$(cat "$PARAM")"
          [[ "$cur" != 0 ]] && echo "$cur" > "$STATE"
          return 0
      }

      is_on_ac() {
          local d online
          while IFS= read -r d; do
              online="$(cat "''${d/type/online}" 2>/dev/null)"
              [[ "$online" == 1 ]] || return 1
          done < <(grep -l "Mains" /sys/class/power_supply/*/type 2>/dev/null)
          return 0
      }

      do_init() {
          is_on_ac || return 0
          save
          echo 0 > "$PARAM"
      }

      do_battery() {
          local v
          v="$(cat "$STATE" 2>/dev/null)"
          [[ -n "$v" ]] || v=10
          echo "$v" > "$PARAM"
      }

      do_ac() {
          save
          echo 0 > "$PARAM"
      }

      usage() {
          echo "Usage: $0 {init|battery|ac}" >&2
          exit 1
      }

      main() {
          case "$1" in
              init)    do_init ;;
              battery) do_battery ;;
              ac)      do_ac ;;
              *)       usage ;;
          esac
      }

      main "$@"
    '';
  };
in {
  boot = {
    blacklistedKernelModules = [
      "iTCO_wdt"
      "sp5100_tco"
      "wdat_wdt"
    ];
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

      #- snd-hda-intel management
      ACTION=="add", SUBSYSTEM=="sound", KERNEL=="card*", DRIVERS=="snd_hda_intel", TEST!="/run/udev/snd-hda-intel-powersave", \
          RUN+="${lib.getExe audioPmCtl} init"

      ACTION=="add|change", SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_TYPE}=="Mains", ENV{POWER_SUPPLY_ONLINE}=="0", TEST=="/sys/module/snd_hda_intel", \
          RUN+="${lib.getExe audioPmCtl} battery"

      ACTION=="add|change", SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_TYPE}=="Mains", ENV{POWER_SUPPLY_ONLINE}=="1", TEST=="/sys/module/snd_hda_intel", \
          RUN+="${lib.getExe audioPmCtl} ac"

      #- audio latency
      DEVPATH=="/devices/virtual/misc/cpu_dma_latency", OWNER="root", GROUP="audio", MODE="0660"
      KERNEL=="rtc0", GROUP="audio"
      KERNEL=="hpet", GROUP="audio"
    '';
  };
  systemd = {
    services.pci-latency = {
      description = "Adjust latency timers for PCI peripherals";
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pciLatencyScript}";
      };
    };

    slices.system = {
      overrideStrategy = "asDropin";
      sliceConfig.ManagedOOMSwap = "kill";
    };

    user.slices.session = {
      overrideStrategy = "asDropin";
      sliceConfig.ManagedOOMPreference = "omit";
    };

    settings.Manager = lib.mapAttrs (_: lib.mkOverride 500) {
      DefaultTimeoutStopSec = "10s";
      DefaultLimitNOFILE = "2048:2097152";
    };

    user.settings.Manager = lib.mapAttrs (_: lib.mkOverride 500) {
      DefaultTimeoutStopSec = "10s";
      DefaultLimitNOFILE = "1024:1048576";
    };

    services."user@" = {
      overrideStrategy = "asDropin";
      serviceConfig.Delegate = "cpu cpuset io memory pids";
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
