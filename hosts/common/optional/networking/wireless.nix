{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (config.nixfiles.networking.wireless) interface;

  # Each password is read from `passwordVariable` in hosts/common/secrets/wifi-<name>.env.
  networks = {
    plus-rpB8 = {
      ssid = "PLUS-rpB8";
      keyManagement = "wpa-psk";
      passwordVariable = "WIFI_PASSWORD";
    };
    t-mobile-0589 = {
      ssid = "T-Mobile_Swiatlowod_0589";
      keyManagement = "sae";
      passwordVariable = "WIFI_T_MOBILE_0589_PASSWORD";
      connection.uuid = "6507ce73-ea67-4cb7-ad6d-dbfe7b82c17f";
    };
    ein-hungriges-gummibaerchen = {
      ssid = "Ein hungriges Gummibärchen";
      keyManagement = "sae";
      passwordVariable = "WIFI_EIN_HUNGRIGES_GUMMIBAERCHEN_PASSWORD";
      connection = {
        uuid = "592388e3-c2b9-469d-b5de-7259d44c6743";
        metered = 1;
      };
    };
  };
in {
  environment.systemPackages = with pkgs; [
    iw
    wirelesstools
  ];

  sops.secrets =
    lib.mapAttrs' (name: _:
      lib.nameValuePair "wifi-${name}" {
        format = "dotenv";
        sopsFile = ../../secrets + "/wifi-${name}.env";
        mode = "0400";
      })
    networks;

  networking.networkmanager.ensureProfiles = {
    environmentFiles =
      lib.mapAttrsToList (name: _: config.sops.secrets."wifi-${name}".path) networks;

    profiles =
      lib.mapAttrs (_: network: {
        connection =
          {
            id = network.ssid;
            type = "wifi";
          }
          // lib.optionalAttrs (interface != null) {interface-name = interface;}
          // network.connection or {};
        wifi = {
          mode = "infrastructure";
          inherit (network) ssid;
        };
        wifi-security = {
          key-mgmt = network.keyManagement;
          psk = "$" + network.passwordVariable;
        };
        ipv4.method = "auto";
        ipv6.method = "auto";
      })
      networks;
  };
}
