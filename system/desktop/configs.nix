{
  config,
  inputs,
  ...
}: {
  hjem = {
    extraModules = [inputs.hjem-impure.hjemModules.default];
    users.percy = {
      impure = {
        enable = true;
        dotsDir = "${../../dots}";
        dotsDirImpure = "/home/percy/NixOS/dots";
      };

      xdg.config.files = let
        dots = config.hjem.users.percy.impure.dotsDir;
      in {
        # it is a requirement to use `dots` for the relinking feature
        "umbriel".source = dots + "/umbriel";
        "kitty".source = dots + "/kitty";
        "noctalia".source = dots + "/noctalia";
        "gtk-4.0/gtk.css".source = dots + "/gtk/gtk.css";
        "gtk-3.0/gtk.css".source = dots + "/gtk/gtk.css";
        "beer".source = dots + "/beer";
      };
    };
  };
}
