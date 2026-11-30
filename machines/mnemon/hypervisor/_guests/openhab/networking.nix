let
  mac = "02:15:9b:87:0a:08";
in
{
  virtualisation.oci-containers.containers.openhab = {
    hostname = "mnemon-openhab";
    networks = [ "rune-lan" ];
    extraOptions = [
      "--mac-address=${mac}"
    ];
  };

  systemd.services.podman-openhab = {
    requires = [
      "container-lan-network.service"
      "netavark-dhcp-proxy.socket"
    ];
    after = [
      "container-lan-network.service"
      "netavark-dhcp-proxy.socket"
    ];
    partOf = [ "container-lan-network.service" ];
  };
}
