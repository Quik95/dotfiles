{
  config,
  lib,
  ...
}: let
  isPlasma = config.desktop == "plasma";
  browser = ["firefox.desktop"];
  fileManager =
    if isPlasma
    then ["org.kde.dolphin.desktop"]
    else ["org.gnome.Nautilus.desktop"];
  imageViewer =
    if isPlasma
    then ["org.kde.gwenview.desktop"]
    else ["org.gnome.Loupe.desktop"];
  pdfViewer =
    if isPlasma
    then ["org.kde.okular.desktop"]
    else ["org.gnome.Papers.desktop"];
  mediaPlayer = ["mpv.desktop"];
  # Plain .txt files open in a lightweight editor; source files stay in Zed.
  plainTextEditor =
    if isPlasma
    then ["org.kde.kate.desktop"]
    else ["org.gnome.TextEditor.desktop"];
  textEditor = ["dev.zed.Zed.desktop"];

  browserMimes = [
    "text/html"
    "text/xml"
    "application/xhtml+xml"
    "application/vnd.mozilla.xul+xml"
    "x-scheme-handler/http"
    "x-scheme-handler/https"
    "x-scheme-handler/about"
    "x-scheme-handler/unknown"
  ];

  textMimes = [
    "text/x-c"
    "text/x-c++"
    "text/x-python"
    "application/x-shellscript"
    "text/markdown"
    "text/x-rust"
  ];

  imageMimes = [
    "image/avif"
    "image/gif"
    "image/jpeg"
    "image/jpg"
    "image/pjpeg"
    "image/png"
    "image/tiff"
    "image/webp"
    "image/x-bmp"
    "image/x-gray"
    "image/x-icb"
    "image/x-ico"
    "image/x-png"
  ];

  videoMimes = [
    "video/x-matroska"
    "video/mp4"
    "video/webm"
  ];

  mkAssociations = mimes: app:
    builtins.listToAttrs (
      map (mime: {
        name = mime;
        value = app;
      })
      mimes
    );
in {
  xdg.configFile."mimeapps.list".force = true;

  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      (mkAssociations browserMimes browser)
      // (mkAssociations textMimes textEditor)
      // (mkAssociations imageMimes imageViewer)
      // (mkAssociations videoMimes mediaPlayer)
      // {
        "text/plain" = plainTextEditor;
        "web-browser" = browser;
        "x-scheme-handler/jetbrains" = ["jetbrains-toolbox.desktop"];
        "x-scheme-handler/fleet" = ["jetbrains-toolbox.desktop"];
        "application/pdf" = pdfViewer;
        "inode/directory" = fileManager;
      };
  };

  programs.plasma.configFile.kdeglobals.General = lib.mkIf isPlasma {
    BrowserApplication = "firefox.desktop";
  };
}
