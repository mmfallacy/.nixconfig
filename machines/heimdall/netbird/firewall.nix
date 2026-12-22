{ config, ... }:
let
  inherit (config.flake.constants.hosts) mnemon;
  inherit (config.flake.constants.networks) aegis forge wsl-vms;
  inherit (config.flake.constants.services) gateway frigate;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      "uci set firewall.aegis_wsl_vms=rule"
      "uci set firewall.aegis_wsl_vms.name='Allow-Aegis-WSL-VMs'"
      "uci set firewall.aegis_wsl_vms.src='${aegis.zone}'"
      "uci set firewall.aegis_wsl_vms.src_ip='${aegis.subnet}'"
      "uci set firewall.aegis_wsl_vms.dest='netbird'"
      "uci set firewall.aegis_wsl_vms.dest_ip='${wsl-vms.subnet}'"
      "uci set firewall.aegis_wsl_vms.family='ipv4'"
      "uci set firewall.aegis_wsl_vms.proto='all'"
      "uci set firewall.aegis_wsl_vms.target='ACCEPT'"

      "uci set firewall.netbird_dns=rule"
      "uci set firewall.netbird_dns.name='Allow-NetBird-DNS'"
      "uci set firewall.netbird_dns.src='netbird'"
      "uci set firewall.netbird_dns.proto='tcp udp'"
      "uci set firewall.netbird_dns.dest_port='53'"
      "uci set firewall.netbird_dns.target='ACCEPT'"

      "uci set firewall.netbird_management=rule"
      "uci set firewall.netbird_management.name='Allow-NetBird-Router-Management'"
      "uci set firewall.netbird_management.src='netbird'"
      "uci set firewall.netbird_management.proto='tcp'"
      "uci set firewall.netbird_management.dest_port='22 80 443'"
      "uci set firewall.netbird_management.target='ACCEPT'"

      "uci set firewall.netbird_gateway=rule"
      "uci set firewall.netbird_gateway.name='Allow-NetBird-Mnemon'"
      "uci set firewall.netbird_gateway.src='netbird'"
      "uci set firewall.netbird_gateway.dest='${forge.zone}'"
      "uci set firewall.netbird_gateway.dest_ip='${gateway.ip}'"
      "uci set firewall.netbird_gateway.proto='tcp'"
      "uci set firewall.netbird_gateway.dest_port='${toString mnemon.ports.ssh} ${toString gateway.ports.http} ${toString gateway.ports.https}'"
      "uci set firewall.netbird_gateway.target='ACCEPT'"

      # WebRTC media goes directly to Frigate, bypassing Caddy.
      "uci set firewall.netbird_frigate_webrtc=rule"
      "uci set firewall.netbird_frigate_webrtc.name='Allow-NetBird-Frigate-WebRTC'"
      "uci set firewall.netbird_frigate_webrtc.src='netbird'"
      "uci set firewall.netbird_frigate_webrtc.dest='${forge.zone}'"
      "uci set firewall.netbird_frigate_webrtc.dest_ip='${frigate.ip}'"
      "uci set firewall.netbird_frigate_webrtc.dest_port='${toString frigate.ports.webrtc}'"
      "uci set firewall.netbird_frigate_webrtc.proto='tcp udp'"
      "uci set firewall.netbird_frigate_webrtc.family='ipv4'"
      "uci set firewall.netbird_frigate_webrtc.target='ACCEPT'"
    ];
  };
}
