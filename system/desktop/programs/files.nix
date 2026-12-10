{
  inputs,
  pkgs,
  ...
}: {
  hjem = {
    extraModules = [inputs.luciole.hjemModules.default];
    users.percy = {
      programs.luciole.enable = true;
    };
  };

  services = {
    gvfs.enable = true;

    udisks2.enable = true;
  };

  xdg.portal = {
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
    config = {
      common = {
        default = ["gtk"];
        "org.freedesktop.impl.portal.FileChooser" = [
          "luciole"
          "gtk"
        ];
      };
      umbriel = {
        default = [
          "umbriel"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = [
          "luciole"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Secret" = "oo7-portal";
      };
    };
  };
}
