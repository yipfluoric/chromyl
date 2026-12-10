{utils, ...}: {
  boot.initrd = {
    luks.devices = {
      "system_i".device = "/dev/disk/by-uuid/3f66a19e-9aef-47eb-8113-75804088cf65";
      "system_ii".device = "/dev/disk/by-uuid/49b11dd5-355d-4a4a-9a0f-c848c1d28c41";
      "system_iii".device = "/dev/disk/by-uuid/3c80e9ce-38b8-4e77-8ccc-087a5a1d751a";
      "system_iv".device = "/dev/disk/by-uuid/d2949260-ad73-421a-91d3-97d48428dccb";
    };
    systemd.services.wipe-root = {
      unitConfig.DefaultDependencies = false;
      serviceConfig.Type = "oneshot";
      wantedBy = ["initrd.target"];
      before = ["sysroot.mount"];

      #- for a raid setup. you NEED to do all of these before we have PROBLEMS.
      #-- what kind of problems?? ONES INVOLVING DATA CORRUPTION/LOSS!!!
      requires = [
        "${utils.escapeSystemdPath "/dev/mapper/system_i"}.device"
        "${utils.escapeSystemdPath "/dev/mapper/system_ii"}.device"
        "${utils.escapeSystemdPath "/dev/mapper/system_iii"}.device"
        "${utils.escapeSystemdPath "/dev/mapper/system_iv"}.device"
      ];

      after = [
        "${utils.escapeSystemdPath "/dev/mapper/system_i"}.device"
        "${utils.escapeSystemdPath "/dev/mapper/system_ii"}.device"
        "${utils.escapeSystemdPath "/dev/mapper/system_iii"}.device"
        "${utils.escapeSystemdPath "/dev/mapper/system_iv"}.device"
        "local-fs-pre.target"
      ];

      script = ''
        mkdir /btrfs_tmp
        mount /dev/mapper/system_i /btrfs_tmp
        trap 'umount /btrfs_tmp' EXIT
        if [[ -e /btrfs_tmp/@ ]]; then
            mkdir -p /btrfs_tmp/old_@
            timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/@)" "+%Y-%m-%-d_%H:%M:%S")
            mv /btrfs_tmp/@ "/btrfs_tmp/old_@/$timestamp"
        fi

        for i in $(find /btrfs_tmp/old_@/ -maxdepth 1 -mtime +30); do
            btrfs subvolume delete --recursive "$i"
        done

        btrfs subvolume create /btrfs_tmp/@
      '';
    };
  };
  fileSystems = {
    "system_i" = {
      device = "/dev/disk/by-uuid/3f66a19e-9aef-47eb-8113-75804088cf65";
      fsType = "luks";
      neededForBoot = true;
      options = ["--debug"];
    };
    "system_ii" = {
      device = "/dev/disk/by-uuid/49b11dd5-355d-4a4a-9a0f-c848c1d28c41";
      fsType = "luks";
      neededForBoot = true;
      options = ["--debug"];
    };
    "system_iii" = {
      device = "/dev/disk/by-uuid/3c80e9ce-38b8-4e77-8ccc-087a5a1d751a";
      fsType = "luks";
      neededForBoot = true;
      options = ["--debug"];
    };
    "system_iv" = {
      device = "/dev/disk/by-uuid/d2949260-ad73-421a-91d3-97d48428dccb";
      fsType = "luks";
      neededForBoot = true;
      options = ["--debug"];
    };
    "/" = {
      device = "/dev/mapper/system_i";
      fsType = "btrfs";
      options = [
        "subvol=@"
        "noatime"
        "lazytime"
        "autodefrag"
        "discard=async"
        "compress=zstd"
      ];
    };

    "/home" = {
      device = "/dev/mapper/system_i";
      fsType = "btrfs";
      options = [
        "subvol=@home"
        "noatime"
        "lazytime"
        "autodefrag"
        "discard=async"
        "compress=zstd"
      ];
    };

    "/nix" = {
      device = "/dev/mapper/system_i";
      fsType = "btrfs";
      options = [
        "subvol=@nix"
        "noatime"
        "lazytime"
        "autodefrag"
        "discard=async"
        "compress=zstd"
      ];
    };

    "/persist" = {
      device = "/dev/mapper/system_i";
      fsType = "btrfs";
      options = [
        "subvol=@persist"
        "noatime"
        "lazytime"
        "autodefrag"
        "discard=async"
        "compress=zstd"
      ];
      neededForBoot = true;
    };

    "/var/log" = {
      device = "/dev/mapper/system_i";
      fsType = "btrfs";
      options = [
        "subvol=@log"
        "noatime"
        "lazytime"
        "autodefrag"
        "discard=async"
        "compress=zstd"
      ];
      neededForBoot = true;
    };

    "/boot" = {
      device = "/dev/disk/by-uuid/B3AA-0D56";
      fsType = "vfat";
      options = ["fmask=0022" "dmask=0022"];
    };
  };
  swapDevices = [
    {device = "/dev/disk/by-uuid/6bb68ba1-d943-4ea1-b745-576585a844dd";}
  ];

  #- persistance
  system.nixos-core.persistence = {
    enable = true;
    stores."/persist" = {
      entries = [
        "/var/lib/bluetooth"
        "/var/lib/nixos"
        "/var/lib/systemd/coredump"
        "/var/lib/sbctl"
        "/var/lib/nordvpn"
        "/var/lib/sops-nix"
        "/etc/NetworkManager/system-connections"
        "/etc/nixos"
        "/etc/ssh"
        {
          target = "/var/lib/colord";
          kind = "directory";
          owner = "colord";
          group = "colord";
          mode = "0750";
        }
        {
          target = "/var/lib/noctalia-greeter";
          kind = "directory";
          owner = "greeter";
          group = "greeter";
          mode = "0750";
        }
      ];
    };
  };
}
