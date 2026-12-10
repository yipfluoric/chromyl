{
  config,
  modules,
  pkgs,
  lib,
  ...
}: {
  imports = with modules; [
    iwd
    dhcpcd
    networkmanager
    pipewire
    wireplumber
    uinput
    i2c
    bluetooth
  ];

  #- keyboard
  i18n.defaultLocale = "en_US.UTF-8";

  services = {
    #- pipewire
    pipewire = {
      enable = true;
      settings = {
        "context.exec" = [
          {
            path = lib.getExe' config.programs.wireplumber.package "wireplumber";
          }
          {
            path = lib.getExe' config.programs.pipewire.package "pipewire-pulse";
          }
        ];
      };

      alsa = {
        enable = true;
        support32Bit = true;
      };

      pulse.enable = true;

      jack.enable = true;
    };

    #- udev shenanigans for keyboard and mouse (atk)
    udev = {
      packages = with pkgs; [
        game-devices-udev-rules
      ];

      extraRules = ''
        SUBSYSTEM=="hidraw", ATTRS{idVendor}=="373b", MODE="0666"
        SUBSYSTEM=="usb", ATTRS{idVendor}=="373b", MODE="0666"

        SUBSYSTEM=="usb", ATTRS{idVendor}=="373b", ATTRS{idProduct}=="11d9", MODE="0666", GROUP="plugdev"
        SUBSYSTEM=="usb", ATTRS{idVendor}=="373b", ATTRS{idProduct}=="1090", MODE="0666", GROUP="plugdev"

        KERNEL=="hidraw*", ATTRS{idVendor}=="373b", MODE="0666"
      '';
    };

    libinput.enable = true;
  };

  #- networking
  networking = {
    firewall = {
      enable = true;
    };

    networkmanager = {
      enable = true;

      wifi = {
        backend = "iwd";
        powersave = true;
      };
    };
  };

  #- bluetooth
  hardware = {
    uinput.enable = true;

    i2c.enable = true;

    bluetooth = {
      enable = true;
      powerOnBoot = false;
      settings.General.Experimental = true;
    };
  };
}
