{
  pkgs,
  lib,
  config,
  ...
}: {
  programs.firefox = {
    policies.ExtensionSettings = lib.listToAttrs (
      map (extension: {
        name = extension.addonId;
        value.private_browsing = true;
      })
      config.programs.firefox.profiles.default.extensions.packages
    );

    profiles.default.extensions = {
      force = true;

      packages = with pkgs.nur.repos.rycee.firefox-addons; [
        bitwarden
        consent-o-matic
        gesturefy
        raindropio
        refined-github
        search-by-image
        sponsorblock
        ublock-origin
        videospeed
        violentmonkey
        youtube-recommended-videos
      ];

      settings."uBlock0@raymondhill.net".settings = {
        selectedFilterLists = [
          "ublock-filters"
          "ublock-badware"
          "ublock-privacy"
          "ublock-unbreak"
          "ublock-quick-fixes"
          "POL-0"
          "POL-3"
        ];
      };

      settings."{506e023c-7f2b-40a3-8066-bc5deb40aebe}".settings = {
        Settings.Gesture.Command.display = false;
      };
    };
  };
}
