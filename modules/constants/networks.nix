{
  flake.constants.networks = {
    br-trunk = {
      name = "br-trunk";
      port = "lan1";
      forge.vlan = 20;
      loki.vlan = 40;
    };
    aegis = {
      name = "lan";
      zone = "lan";
      gateway = "192.168.1.1";
      netmask = "255.255.255.0";
      subnet = "192.168.1.0/24";
      ssid = "Heimdall-Aegis";
    };
    wsl-vms.subnet = "192.168.122.0/24";
    forge = {
      name = "forge";
      zone = "forge";
      gateway = "192.168.20.1";
      netmask = "255.255.255.0";
      subnet = "192.168.20.0/24";
    };
    loki = {
      name = "loki";
      zone = "loki";
      gateway = "192.168.40.1";
      netmask = "255.255.255.0";
      subnet = "192.168.40.0/24";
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
