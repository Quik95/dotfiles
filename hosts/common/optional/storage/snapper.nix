{env, ...}: let
  mkConfig = subvolume: limits:
    {
      SUBVOLUME = subvolume;
      FSTYPE = "btrfs";

      ALLOW_USERS = [env.username];
      # Grants ALLOW_USERS an ACL on .snapshots, without which the snapshots are
      # listed but their files cannot be opened.
      SYNC_ACL = true;

      TIMELINE_CREATE = true;
      TIMELINE_CLEANUP = true;
      TIMELINE_LIMIT_WEEKLY = 0;
      TIMELINE_LIMIT_MONTHLY = 0;
      TIMELINE_LIMIT_QUARTERLY = 0;
      TIMELINE_LIMIT_YEARLY = 0;
    }
    // limits;
in {
  # Snapshots stop at subvolume boundaries. tmpfiles only creates missing
  # paths, so an existing directory has to be migrated by hand.
  systemd.tmpfiles.rules = [
    "v /home/.snapshots 0750 root root -"
    "v ${env.homeDirectory}/Projects 0755 ${env.username} users -"
    "v ${env.homeDirectory}/Projects/.snapshots 0750 root root -"
    "v ${env.homeDirectory}/Videos 0755 ${env.username} users -"
    "v ${env.homeDirectory}/Videos/.snapshots 0750 root root -"
  ];

  # Replaceable data kept out of the home snapshots. User rules keep created
  # parent directories owned by the user.
  systemd.user.tmpfiles.users.${env.username}.rules = [
    "v %h/.cache 0700 - - -"
    "v %h/.local/share/Steam 0700 - - -"
    "v %h/.local/share/baloo 0755 - - -"
    "v %h/.local/share/cargo 0755 - - -"
    "v %h/.local/share/containers 0700 - - -"
    "v %h/.local/share/flatpak 0755 - - -"
  ];

  services.snapper = {
    persistentTimer = true;

    configs = {
      home = mkConfig "/home" {
        TIMELINE_LIMIT_HOURLY = 24;
        TIMELINE_LIMIT_DAILY = 7;
      };
      projects = mkConfig "${env.homeDirectory}/Projects" {
        TIMELINE_LIMIT_HOURLY = 24;
        TIMELINE_LIMIT_DAILY = 3;
      };
      videos = mkConfig "${env.homeDirectory}/Videos" {
        TIMELINE_LIMIT_HOURLY = 0;
        TIMELINE_LIMIT_DAILY = 2;
      };
    };
  };
}
