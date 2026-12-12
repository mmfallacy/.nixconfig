{ config, ... }:
{
  flake.constants.services = {
    gateway = {
      name = "gateway";
      # Native Caddy service on Mnemon; no separate NIC or DHCP reservation.
      ip = config.flake.constants.hosts.mnemon.ip;
      ports = {
        http = 80;
        https = 443;
      };
    };
    hermes = rec {
      name = "hermes";
      hostname = "mnemon-hermes";
      shortDomain = "hermes.mnemon";
      domain = "${shortDomain}.${config.flake.constants.domain}";
      ip = "192.168.40.10";
      mac = "02:15:9b:87:40:10";
      ports.http = 9120;
    };
    openclaw = rec {
      name = "openclaw";
      hostname = "mnemon-openclaw";
      shortDomain = "openclaw.mnemon";
      domain = "${shortDomain}.${config.flake.constants.domain}";
      ip = "192.168.40.11";
      mac = "02:15:9b:87:40:11";
      ports.http = 18789;
    };
    mausbot = rec {
      name = "mausbot";
      hostname = "mnemon-mausbot";
      shortDomain = "mausbot.mnemon";
      domain = "${shortDomain}.${config.flake.constants.domain}";
      ip = "192.168.40.10";
      mac = "02:15:9b:87:40:10";
      ports.http = 80;
    };
    haos = rec {
      name = "haos";
      hostname = "mnemon-haos";
      shortDomain = "haos.mnemon";
      domain = "${shortDomain}.${config.flake.constants.domain}";
      ip = "192.168.20.11";
      mac = "52:54:00:a6:c4:01";
      ports.http = 80;
    };
    openhab = rec {
      name = "openhab";
      hostname = "mnemon-openhab";
      shortDomain = "openhab.mnemon";
      domain = "${shortDomain}.${config.flake.constants.domain}";
      ip = "192.168.20.12";
      mac = "02:15:9b:87:0a:08";
      ports.http = 8080;
    };
    frigate = rec {
      name = "frigate";
      hostname = "mnemon-frigate";
      shortDomain = "frigate.mnemon";
      domain = "${shortDomain}.${config.flake.constants.domain}";
      ip = "192.168.20.13";
      mac = "02:15:9b:87:0a:09";
      ports = {
        http = 8971;
        webrtc = 8555;
      };
    };
  };
}
