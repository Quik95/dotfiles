{pkgs, ...}: {
  programs.plasma = {
    shortcuts = {
      kwin = {
        "Window Close" = "Alt+Q";
      };
      "org.kde.spectacle.desktop" = {
        "RectangularRegionScreenShot" = "Ctrl+Delete";
      };
    };

    kwin = {
      edgeBarrier = 0;
      cornerBarrier = false;
      nightLight = {
        enable = true;
        mode = "automatic";
      };
    };

    input.keyboard = {
      layouts = [
        {layout = "pl";}
      ];
      repeatDelay = 200;
      repeatRate = 66.67;
    };

    configFile.kwinrc = {
      Windows = {
        FocusPolicy = "FocusFollowsMouse";
      };
      Desktops = {
        Number = 1;
      };
      Plugins.wobblywindowsEnabled = true;
      "Effect-wobblywindows" = {
        AdvancedMode = true;
        Stiffness = 50;
      };
      # Use KDE's native virtual keyboard (plasma-keyboard, shipped by the NixOS
      # plasma6 module) as KWin's Wayland input method; KWin has no default.
      Wayland.InputMethod = "${pkgs.kdePackages.plasma-keyboard}/share/applications/org.kde.plasma.keyboard.desktop";
    };

    configFile.kcminputrc.Keyboard.NumLock = 0;

    powerdevil = {
      AC = {
        autoSuspend = {
          action = "sleep";
          idleTimeout = 1800;
        };
        turnOffDisplay = {
          idleTimeout = 180;
        };
        whenLaptopLidClosed = "turnOffScreen";
        inhibitLidActionWhenExternalMonitorConnected = true;
      };
      battery = {
        autoSuspend = {
          action = "sleep";
          idleTimeout = 1800;
        };
        turnOffDisplay = {
          idleTimeout = 180;
        };
        whenLaptopLidClosed = "sleep";
        inhibitLidActionWhenExternalMonitorConnected = true;
      };
      lowBattery = {
        powerProfile = "powerSaving";
      };
    };
  };
}
