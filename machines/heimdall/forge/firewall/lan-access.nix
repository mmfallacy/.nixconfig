{ config, ... }:
let
  inherit (config.flake.constants) hosts services networks;
in
{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    uci.rawUci =
      let
        # Aegis and the main wired LAN share the lan firewall zone.
        allowAegisICMP = [
          "uci set firewall.aegis_forge_icmp=rule"
          "uci set firewall.aegis_forge_icmp.name='Allow-Aegis-ICMP-To-Forge'"
          "uci set firewall.aegis_forge_icmp.src='${networks.aegis.zone}'"
          "uci set firewall.aegis_forge_icmp.dest='${networks.forge.zone}'"
          "uci set firewall.aegis_forge_icmp.proto='icmp'"
          "uci set firewall.aegis_forge_icmp.family='ipv4'"
          "uci set firewall.aegis_forge_icmp.target='ACCEPT'"
        ];

        allowAegisSSHToMnemon = [
          "uci set firewall.aegis_mnemon_ssh=rule"
          "uci set firewall.aegis_mnemon_ssh.name='Allow-Aegis-SSH-To-Mnemon'"
          "uci set firewall.aegis_mnemon_ssh.src='${networks.aegis.zone}'"
          "uci set firewall.aegis_mnemon_ssh.dest='${networks.forge.zone}'"
          "uci set firewall.aegis_mnemon_ssh.dest_ip='${hosts.mnemon.ip}'"
          "uci set firewall.aegis_mnemon_ssh.dest_port='${toString hosts.mnemon.ports.ssh}'"
          "uci set firewall.aegis_mnemon_ssh.proto='tcp'"
          "uci set firewall.aegis_mnemon_ssh.family='ipv4'"
          "uci set firewall.aegis_mnemon_ssh.target='ACCEPT'"
        ];

        allowAegisGateway = [
          "uci set firewall.aegis_gateway=rule"
          "uci set firewall.aegis_gateway.name='Allow-Aegis-Gateway'"
          "uci set firewall.aegis_gateway.src='${networks.aegis.zone}'"
          "uci set firewall.aegis_gateway.dest='${networks.forge.zone}'"
          "uci set firewall.aegis_gateway.dest_ip='${services.gateway.ip}'"
          "uci set firewall.aegis_gateway.dest_port='${toString services.gateway.ports.http} ${toString services.gateway.ports.https}'"
          "uci set firewall.aegis_gateway.proto='tcp'"
          "uci set firewall.aegis_gateway.family='ipv4'"
          "uci set firewall.aegis_gateway.target='ACCEPT'"
        ];

        retireDirectWebAccess = [
          # Ensure each section exists before deletion, including on repeated pushes.
          # Only UCI commands are allowed here; commit happens after all rules.
          "uci set firewall.aegis_haos=rule"
          "uci delete firewall.aegis_haos"
          "uci set firewall.aegis_openhab=rule"
          "uci delete firewall.aegis_openhab"
          "uci set firewall.aegis_frigate=rule"
          "uci delete firewall.aegis_frigate"
        ];

        allowAegisFrigateWebrtc = [
          "uci set firewall.aegis_frigate_webrtc=rule"
          "uci set firewall.aegis_frigate_webrtc.name='Allow-Aegis-Frigate-WebRTC'"
          "uci set firewall.aegis_frigate_webrtc.src='${networks.aegis.zone}'"
          "uci set firewall.aegis_frigate_webrtc.dest='${networks.forge.zone}'"
          "uci set firewall.aegis_frigate_webrtc.dest_ip='${services.frigate.ip}'"
          "uci set firewall.aegis_frigate_webrtc.dest_port='${toString services.frigate.ports.webrtc}'"
          "uci set firewall.aegis_frigate_webrtc.proto='tcp udp'"
          "uci set firewall.aegis_frigate_webrtc.family='ipv4'"
          "uci set firewall.aegis_frigate_webrtc.target='ACCEPT'"
        ];
      in
      lib.flatten [
        allowAegisICMP
        allowAegisSSHToMnemon
        allowAegisGateway
        retireDirectWebAccess
        allowAegisFrigateWebrtc
      ];
  };
}
