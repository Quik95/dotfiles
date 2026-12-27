{
  config,
  lib,
  pkgs,
  ...
}: let
  # KDE recognises its built-in places by `systemId`; entries without one are user bookmarks.
  places = [
    {
      href = "file://${config.home.homeDirectory}";
      title = "Home";
      icon = "user-home";
      systemId = 0;
    }
    {
      href = "file://${config.home.homeDirectory}/Desktop";
      title = "Desktop";
      icon = "user-desktop";
      systemId = 1;
    }
    {
      href = "file://${config.home.homeDirectory}/Documents";
      title = "Documents";
      icon = "folder-documents";
      systemId = 2;
    }
    {
      href = "file://${config.home.homeDirectory}/Downloads";
      title = "Downloads";
      icon = "folder-downloads";
      systemId = 3;
    }
    {
      href = "file://${config.home.homeDirectory}/Music";
      title = "Music";
      icon = "folder-music";
      systemId = 6;
    }
    {
      href = "file://${config.home.homeDirectory}/Pictures";
      title = "Pictures";
      icon = "folder-pictures";
      systemId = 7;
    }
    {
      href = "file://${config.home.homeDirectory}/Videos";
      title = "Videos";
      icon = "folder-videos";
      systemId = 8;
    }
    {
      href = "remote:/";
      title = "Network";
      icon = "folder-network";
      systemId = 4;
    }
    {
      href = "trash:/";
      title = "Trash";
      icon = "user-trash";
      systemId = 5;
    }
    {
      href = "recentlyused:/files";
      title = "Recent Files";
      icon = "document-open-recent";
      systemId = 9;
    }
    {
      href = "recentlyused:/locations";
      title = "Recent Locations";
      icon = "folder-open-recent";
      systemId = 10;
    }
    {
      href = "file://${config.home.homeDirectory}/Projects";
      title = "Projects";
      icon = "folder-development";
    }
    {
      href = "file:///tmp";
      title = "Temp Dir";
      icon = "folder-temp";
    }
  ];

  freedesktop = "http://freedesktop.org";
  kde = "http://www.kde.org";

  mkBookmark = place: {
    "@href" = place.href;
    inherit (place) title;
    info.metadata =
      [
        {
          "@owner" = freedesktop;
          "bookmark:icon"."@name" = place.icon;
        }
      ]
      ++ lib.optional (place ? systemId) {
        "@owner" = kde;
        ID = "1776506197/${toString place.systemId}";
        isSystemItem = true;
      };
  };
in {
  xdg.dataFile."user-places.xbel" = {
    force = true;
    source = (pkgs.formats.xml {}).generate "user-places.xbel" {
      xbel = {
        "@xmlns:bookmark" = "http://www.freedesktop.org/standards/desktop-bookmarks";
        "@xmlns:kdepriv" = "http://www.kde.org/kdepriv";
        "@xmlns:mime" = "http://www.freedesktop.org/standards/shared-mime-info";
        info.metadata = {
          "@owner" = kde;
          kde_places_version = 4;
          withRecentlyUsed = true;
          withBaloo = true;
          GroupState-Places-IsHidden = false;
          GroupState-Remote-IsHidden = false;
          GroupState-Devices-IsHidden = false;
          GroupState-RemovableDevices-IsHidden = false;
          GroupState-Tags-IsHidden = false;
          GroupState-RecentlySaved-IsHidden = false;
          GroupState-SearchFor-IsHidden = false;
        };
        bookmark = map mkBookmark places;
      };
    };
  };
}
