{lib, ...}: {
  programs.foliate = {
    enable = true;
    settings = {
      library = {
        view-mode = "grid";
        show-covers = true;
      };
      "viewer/view" = {
        scrolled = false;
        theme = "sepia";
        autohide-cursor = true;
      };
      "viewer/font" = {
        default-size = lib.hm.gvariant.mkUint32 18;
      };
    };
  };
}
