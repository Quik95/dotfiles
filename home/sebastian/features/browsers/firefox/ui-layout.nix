{
  lib,
  extensions,
}: let
  # Firefox names an extension's toolbar button after its add-on ID (makeWidgetId).
  widgetId = addonId:
    lib.stringAsChars (char:
      if builtins.match "[a-z0-9_-]" char != null
      then char
      else "_") (lib.toLower addonId)
    + "-browser-action";
  widgets = lib.listToAttrs (map (extension:
      lib.nameValuePair (lib.getName extension) (widgetId extension.addonId))
    extensions);
in {
  placements = {
    "widget-overflow-fixed-list" = [];
    "unified-extensions-area" = [
      widgets.consent-o-matic
      widgets.videospeed
      widgets.refined-github
      widgets.violentmonkey
      widgets.search-by-image
      widgets.aiblock-for-youtube
      widgets.gesturefy
      widgets.raindropio
      widgets.sponsorblock
    ];
    "nav-bar" = [
      "back-button"
      "forward-button"
      "stop-reload-button"
      "vertical-spacer"
      "customizableui-special-spring1"
      "urlbar-container"
      "customizableui-special-spring2"
      "downloads-button"
      "screenshot-button"
      "unified-extensions-button"
      "fxa-toolbar-menu-button"
      "reset-pbm-toolbar-button"
      widgets.ublock-origin
      widgets.youtube-recommended-videos
      widgets.bitwarden
    ];
    "toolbar-menubar" = [
      "menubar-items"
    ];
    "TabsToolbar" = [
      "tabbrowser-tabs"
      "new-tab-button"
      "customizableui-special-spring3"
      "alltabs-button"
      "ai-window-toggle"
      "smartwindow-group-tabs-button"
    ];
    "vertical-tabs" = [];
    "PersonalToolbar" = [
      "personal-bookmarks"
    ];
  };
  seen = [
    widgets.consent-o-matic
    widgets.youtube-recommended-videos
    widgets.videospeed
    widgets.refined-github
    widgets.ublock-origin
    widgets.bitwarden
    widgets.violentmonkey
    widgets.raindropio
    widgets.sponsorblock
    widgets.search-by-image
    "developer-button"
    "screenshot-button"
    "reset-pbm-toolbar-button"
    widgets.aiblock-for-youtube
    widgets.gesturefy
    "ai-window-toggle"
    "smartwindow-group-tabs-button"
  ];
  dirtyAreaCache = [
    "unified-extensions-area"
    "nav-bar"
    "vertical-tabs"
    "toolbar-menubar"
    "TabsToolbar"
    "PersonalToolbar"
  ];
  currentVersion = 28;
  newElementCount = 3;
}
