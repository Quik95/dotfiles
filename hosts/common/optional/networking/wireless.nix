{
  config,
  pkgs,
  ...
}: {
  environment.systemPackages = with pkgs; [
    iw
    wirelesstools
  ];

  sops = {
    defaultSopsFile = ../../secrets/wifi-plus-rpB8.env;

    secrets = {
      wifi-plus-rpB8 = {
        format = "dotenv";
        sopsFile = ../../secrets/wifi-plus-rpB8.env;
        mode = "0400";
      };
      wifi-t-mobile-0589 = {
        format = "dotenv";
        sopsFile = ../../secrets/wifi-t-mobile-0589.env;
        mode = "0400";
      };
    };
  };

  networking.networkmanager.ensureProfiles = {
    environmentFiles = [
      config.sops.secrets.wifi-plus-rpB8.path
      config.sops.secrets.wifi-t-mobile-0589.path
    ];

    profiles.plus-rpB8 = {
      connection = {
        id = "PLUS-rpB8";
        type = "wifi";
      };
      wifi = {
        mode = "infrastructure";
        ssid = "PLUS-rpB8";
      };
      wifi-security = {
        key-mgmt = "wpa-psk";
        psk = "$WIFI_PASSWORD";
      };
      ipv4.method = "auto";
      ipv6.method = "auto";
    };

    profiles.t-mobile-0589 = {
      connection = {
        id = "T-Mobile_Swiatlowod_0589";
        uuid = "6507ce73-ea67-4cb7-ad6d-dbfe7b82c17f";
        type = "wifi";
      };
      wifi = {
        mode = "infrastructure";
        ssid = "T-Mobile_Swiatlowod_0589";
      };
      wifi-security = {
        key-mgmt = "sae";
        psk = "$WIFI_T_MOBILE_0589_PASSWORD";
      };
      ipv4.method = "auto";
      ipv6.method = "auto";
    };
  };
}
