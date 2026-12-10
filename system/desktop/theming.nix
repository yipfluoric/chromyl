{
  modules,
  inputs,
  pkgs,
  ...
}: {
  imports = [inputs.qtengine.nixosModules.default
    modules.dconf];
  environment.systemPackages = with pkgs; [
    papirus-icon-theme
    klassy
    adw-gtk3
    posy-cursors
  ];
  fonts = {
    enableDefaultPackages = true;

    packages = with pkgs; [
      maple-mono.NF-CN-unhinted
    ];

    fontconfig = {
      useEmbeddedBitmaps = false;

      hinting.style = "full";
      subpixel = {
        lcdfilter = "light";
        rgba = "rgb";
      };

      defaultFonts = {
        serif = [
          "Maple Mono NF CN"
          "Noto Color Emoji"
        ];
        sansSerif = [
          "Maple Mono NF CN"
          "Noto Color Emoji"
        ];
        monospace = [
          "Maple Mono NF CN"
          "Noto Color Emoji"
        ];
      };
    };
  };
  security.pam.environment.QT_QPA_PLATFORMTHEME = "qtengine";
  programs = {
    qtengine = {
      enable = true;

      config = {
        theme = {
          colorScheme = "$XDG_DATA_HOME/color-schemes/noctalia.colors";
          iconTheme = "Papirus";
          style = "klassy";

          font = {
            family = "Maple Mono NF CN";
            size = 11;
            weight = -1;
          };

          fontFixed = {
            family = "Maple Mono NF CN";
            size = 11;
            weight = -1;
          };
        };

        misc = {
          singleClickActivate = false;
          menusHaveIcons = true;
          shortcutsForContextMenus = true;
        };
      };
    };
    dconf.profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface" = {
          gtk-theme = "adw-gtk3";
          icon-theme = "Papirus";
          font-name = "Maple Mono NF CN 11";
          document-font-name = "Maple Mono NF CN 11";
          monospace-font-name = "Maple Mono NF CN 11";
        };
      }
    ];
  };
}
