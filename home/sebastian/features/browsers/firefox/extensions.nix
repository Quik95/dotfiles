{
  pkgs,
  lib,
  config,
  sources,
  ...
}: let
  firefoxAddons = pkgs.nur.repos.rycee.firefox-addons;

  aiblock-for-youtube = let
    source = sources.aiblock-for-youtube;
  in
    firefoxAddons.buildFirefoxXpiAddon {
      inherit (source) pname;
      version = baseNameOf source.version;
      addonId = "ai-channel-blocker@aiblock.extension";
      inherit (source.src) urls;
      sha256 = source.src.outputHash;
      meta = {
        homepage = "https://addons.mozilla.org/firefox/addon/ai-channel-blocker-for-youtube/";
        description = "Filter AI-generated YouTube channels using community-maintained lists";
        license = lib.licenses.mit;
        platforms = lib.platforms.all;
      };
    };
in {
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

      packages = with firefoxAddons; [
        aiblock-for-youtube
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
          "easylist"
          "easyprivacy"
          "urlhaus-1"
          "plowe-0"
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
