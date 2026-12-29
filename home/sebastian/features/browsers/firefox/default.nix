{
  pkgs,
  config,
  lib,
  env,
  ...
}: {
  imports = [
    ./extensions.nix
  ];

  stylix.targets.firefox = {
    enable = true;
    profileNames = ["default"];
  };

  programs.firefox = {
    enable = true;
    package = pkgs.firefox-bin;
    configPath = "${config.xdg.configHome}/mozilla/firefox";
    languagePacks = ["en-GB" "pl"];
    policies = {
      DefaultDownloadDirectory = "/tmp";
      DontCheckDefaultBrowser = true;
      HardwareAcceleration = true;
      NoDefaultBookmarks = true;
      ExtensionUpdate = true;
      NetworkPrediction = true;
      DisableAppUpdate = true;
      DisplayBookmarksToolbar = "newtab";
      SearchBar = "unified";
    };

    profiles.default = {
      isDefault = true;
      name = "default";
      search = import ./search.nix {
        inherit lib;
        inherit (env) searchEngines;
      };

      settings =
        {
          # General settings
          "extensions.autoDisableScopes" = 0;
          "browser.startup.homepage" = "about:blank";
          "browser.urlbar.trimURLs" = true;
          "browser.search.suggest.enabled" = true;
          "ui.key.menuAccessKey" = 0;
          "pdfjs.enableHighlightFloatingButton" = false;

          # Performance
          "gfx.webrender.all" = true;
          "media.hardware-video-decoding.force-enabled" = true;

          # Wayland-specific improvements
          "widget.use-xdg-desktop-portal.file-picker" = 1;
          "widget.use-xdg-desktop-portal.mime-handler" = 1;

          # Security
          "dom.security.https_only_mode" = true;
          "dom.security.https_only_mode_ever_enabled" = true;

          # Network
          "network.trr.mode" = 3;
          "network.trr.uri" = "https://dns.quad9.net/dns-query";
          "network.trr.bootstrapAddr" = "9.9.9.9";
          "network.dns.echconfig.enabled" = true;

          # UI improvements
          "browser.tabs.loadInBackground" = true;
          "browser.tabs.closeWindowWithLastTab" = true;
          "browser.tabs.warnOnClose" = false;
          "browser.tabs.warnOnCloseOtherTabs" = false;
          "browser.download.useDownloadDir" = false;
          "browser.toolbars.bookmarks.showOtherBookmarks" = false;
          "sidebar.visibility" = "hide-launcher";

          # Address bar suggestions
          "browser.urlbar.suggest.bookmark" = true;
          "browser.urlbar.suggest.history" = true;
          "browser.urlbar.suggest.openpage" = true;
          "browser.urlbar.suggest.topsites" = true;
          "browser.urlbar.suggest.engines" = true;
          "browser.urlbar.suggest.quicksuggest.sponsored" = false;
          "browser.urlbar.suggest.quicksuggest.all" = false;

          # Mouse gestures
          "ui.context_menus.after_mouseup" = true;

          # Spellcheck
          "spellchecker.dictionary" = "pl,en-GB";
          "layout.spellcheckDefault" = 2;

          # Dark theme
          "ui.systemUsesDarkTheme" = 1;
          "browser.theme.dark-private-windows" = true;
          "layout.css.prefers-color-scheme.content-override" = 0;
        }
        // {
          "browser.uiCustomization.state" = import ./ui-layout.nix {
            inherit lib;
            extensions = config.programs.firefox.profiles.default.extensions.packages;
          };
        };
    };
  };
}
