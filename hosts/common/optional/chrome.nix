# System policies for Google Chrome, which reads them only from /etc. They mirror
# home/sebastian/features/browsers/firefox; the package and its flags live in
# home/sebastian/features/browsers/chrome.nix.
{
  lib,
  env,
  ...
}: let
  ublockOriginLite = "ddkjiahejlhfcafbddmgiahcphecmpfh";

  # Force-installed and updated from the Chrome Web Store.
  mkExtension = settings: id:
    lib.nameValuePair id ({
        installation_mode = "force_installed";
        update_url = "https://clients2.google.com/service/update2/crx";
      }
      // settings);

  pinned = [
    ublockOriginLite
    "khncfooichmfjbepaaaebmommgaepoid" # Unhook
    "nngceckbapebfimnlniiiahkandclblb" # Bitwarden
  ];

  unpinned = [
    "opehoedgoiggiecjdlmmgjgdegjgoaim" # AiBlock for YouTube
    "mdjildafknihdffpkfmmpnpoiajfjnjd" # Consent-O-Matic
    "ldgfbffkinooeloadekpmfoklnobpien" # Raindrop.io
    "hlepfoohegkhhmjieoechaddaejaokhf" # Refined GitHub
    "cnojnbdhbhnkbcieeekonklommdnndci" # Search by Image
    "mnjggcdmjocbbbhaepdhchncahnbgone" # SponsorBlock
    "nffaoalbilbmmfgbnbgppjihopabppdk" # Video Speed Controller
    "jinjaccalgkegednnccohejagnlnfdag" # Violentmonkey
  ];

  mkSiteSearch = {
    name,
    alias,
    template,
    queryParam,
    extraParams ? {},
    ...
  }: {
    inherit name;
    shortcut = alias;
    url =
      "${template}?${queryParam}={searchTerms}"
      + lib.concatStrings (lib.mapAttrsToList (param: value: "&${param}=${value}") extraParams);
  };
in {
  programs.chromium = {
    enable = true;

    extraOpts = {
      # General settings
      BackgroundModeEnabled = false;
      DefaultBrowserSettingEnabled = false;
      PromptForDownloadLocation = true;
      RestoreOnStartup = 4; # Open RestoreOnStartupURLs
      RestoreOnStartupURLs = ["about:blank"];

      # Performance
      HardwareAccelerationModeEnabled = true;
      NetworkPredictionOptions = 0; # Always

      # Security and network
      DnsOverHttpsMode = "secure";
      DnsOverHttpsTemplates = "https://dns.quad9.net/dns-query";
      HttpsOnlyMode = "force_enabled";

      # Address bar
      SearchSuggestEnabled = true;
      SiteSearchSettings = map mkSiteSearch (lib.attrValues env.searchEngines);

      # Spellcheck
      SpellcheckEnabled = true;
      SpellcheckLanguage = ["pl" "en-GB"];

      ExtensionSettings = lib.listToAttrs (
        map (mkExtension {toolbar_pin = "default_pinned";}) pinned
        ++ map (mkExtension {}) unpinned
      );

      # The remaining Firefox filter lists are enabled by default or unavailable.
      "3rdparty".extensions.${ublockOriginLite}.rulesets = ["+pol-0" "+pol-3"];
    };

    # Chrome accepts this policy only as a recommendation.
    extraOptsRecommended.DefaultDownloadDirectory = "/tmp";
  };
}
