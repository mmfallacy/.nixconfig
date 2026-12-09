{ config, ... }:
{
  flake.constants.services = {
    gateway = {
      name = "gateway";
      # Native Caddy service on Mnemon; no separate NIC or DHCP reservation.
      ip = config.flake.constants.hosts.mnemon.ip;
      ports.http = 80;
    };
    mausbot = {
      name = "mausbot";
      hostname = "mnemon-mausbot";
      domain = "mnemon-mausbot.internal";
      ip = "192.168.40.10";
      mac = "02:15:9b:87:40:10";
      ports.http = 80;
    };
    haos = {
      name = "haos";
      hostname = "mnemon-haos";
      domain = "mnemon-haos.internal";
      ip = "192.168.20.11";
      mac = "52:54:00:a6:c4:01";
      ports.http = 80;
    };
    openhab = {
      name = "openhab";
      hostname = "mnemon-openhab";
      domain = "mnemon-openhab.internal";
      ip = "192.168.20.12";
      mac = "02:15:9b:87:0a:08";
      ports.http = 8080;
    };
    frigate = {
      name = "frigate";
      hostname = "mnemon-frigate";
      domain = "mnemon-frigate.internal";
      ip = "192.168.20.13";
      mac = "02:15:9b:87:0a:09";
      ports = {
        http = 8971;
        webrtc = 8555;
      };
    };
  };
}
