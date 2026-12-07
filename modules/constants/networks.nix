{
  flake.constants.networks = {
    aegis = {
      name = "lan";
      zone = "lan";
      gateway = "192.168.1.1";
      netmask = "255.255.255.0";
      subnet = "192.168.1.0/24";
      ssid = "Heimdall-Aegis";
    };
    forge = {
      name = "forge";
      zone = "forge";
      bridge = "br-trunk";
      gateway = "192.168.20.1";
      netmask = "255.255.255.0";
      subnet = "192.168.20.0/24";
    };
    rune = {
      name = "rune";
      zone = "rune";
      bridge = "br-rune";
      gateway = "192.168.30.1";
      netmask = "255.255.255.0";
      subnet = "192.168.30.0/24";
      ssid = "Heimdall-Rune";
    };
    veil = {
      name = "veil";
      zone = "veil";
      bridge = "br-veil";
      gateway = "192.168.100.1";
      netmask = "255.255.255.0";
      subnet = "192.168.100.0/24";
      ssid = "Heimdall-Veil";
    };
  };
}
