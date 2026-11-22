{env, ...}: let
  gsconnectDisabledPlugins = [
    "clipboard"
    "contacts"
    "mpris"
    "notification"
    "ping"
    "runcommand"
    "sftp"
    "sms"
    "systemvolume"
    "telephony"
  ];
in {
  # The package itself comes from programs.kdeconnect in
  # hosts/common/optional/desktop/gnome, which is also what opens the firewall ports;
  # the settings here configure the shell extension.
  dconf.settings = {
    "org/gnome/shell/extensions/gsconnect" = {
      # Keep GSConnect available for the existing pairing, but make it inert
      # unless its functionality is explicitly enabled again below.
      show-indicators = false;
      keep-alive-when-locked = false;
      create-native-messaging-hosts = false;
      debug = false;
      discoverable = false;
    };

    "org/gnome/shell/extensions/gsconnect/device/${env.phoneDeviceId}" = {
      disabled-plugins = gsconnectDisabledPlugins;
      menu-actions = [];
    };
  };
}
