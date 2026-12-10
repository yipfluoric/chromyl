{
  inputs,
  config,
  pkgs,
  ...
}: {
  programs = {
    brave-origin.enable = true;
    firefox = {
      enable = true;
      package = inputs.firefox-nightly.packages.${pkgs.stdenv.hostPlatform.system}.firefox-nightly-bin;
      nativeMessagingHosts = with pkgs; [pywalfox-native];
      languagePacks = ["en-US"];

      policies = {
        #- updates
        AppAutoUpdate = false;
        BackgroundAppUpdate = false;

        #- disable features
        DisableBuiltinPDFViewer = true;
        DisableFirefoxStudies = true;
        DisableFirefoxScreenshots = true;
        DisableMasterPasswordCreation = true;
        DisableSetDesktopBackground = true;
        DisablePocket = true;
        DisableTelemetry = true;
        DisableFormHistory = true;
        DisablePasswordReveal = true;

        #- dont block abouts
        BlockAboutConfig = false;
        BlockAboutProfiles = false;
        BlockAboutSupport = false;

        #- ui/behavior
        DisplayMenuBar = "never";
        DontCheckDefaultBrowser = true;
        HardwareAcceleration = true;
        OfferToSaveLogins = false;
        DefaultDownloadDirectory = config.xdg.userDirs.download;
      };

      profiles.default.search = {
        force = true;
        default = "ddg";
        privateDefault = "ddg";

        engines = {
          "Nix Options" = {
            definedAliases = ["@no"];
            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            urls = [{template = "https://search.nixos.org/options?channel=unstable&query={searchTerms}";}];
          };
          "Nix Packages" = {
            definedAliases = ["@np"];
            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            urls = [{template = "https://search.nixos.org/packages?channel=unstable&query={searchTerms}";}];
          };
          "NixOS Wiki" = {
            definedAliases = ["@nw"];
            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            urls = [{template = "https://wiki.nixos.org/w/index.php?search={searchTerms}";}];
          };
        };
      };
    };
  };
}
