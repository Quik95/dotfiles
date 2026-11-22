{
  # Ignore DHCP-provided DNS so only the servers below are used
  networking.networkmanager = {
    enable = true;
    dns = "none";
  };

  # NetworkManager enables ModemManager by default; no LTE/5G modem here.
  networking.modemmanager.enable = false;

  # Quad9, malware-blocking, DNSSEC-validating
  networking.nameservers = ["9.9.9.9" "149.112.112.112" "2620:fe::fe"];
}
