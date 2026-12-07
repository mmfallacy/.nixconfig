{ config, ... }:
let
  inherit (config.flake.constants) hosts services networks;
in
{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    uci.rawUci =
      let
        # Aegis and the main wired LAN share the lan firewall zone.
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

        allowAegisHomeAssistant = [
          "uci set firewall.aegis_haos=rule"
          "uci set firewall.aegis_haos.name='Allow-Aegis-Home-Assistant'"
          "uci set firewall.aegis_haos.src='${networks.aegis.zone}'"
          "uci set firewall.aegis_haos.dest='${networks.forge.zone}'"
          "uci set firewall.aegis_haos.dest_ip='${services.haos.ip}'"
          "uci set firewall.aegis_haos.dest_port='${toString services.haos.ports.http}'"
          "uci set firewall.aegis_haos.proto='tcp'"
          "uci set firewall.aegis_haos.family='ipv4'"
          "uci set firewall.aegis_haos.target='ACCEPT'"
        ];

        allowAegisOpenhab = [
          "uci set firewall.aegis_openhab=rule"
          "uci set firewall.aegis_openhab.name='Allow-Aegis-openHAB'"
          "uci set firewall.aegis_openhab.src='${networks.aegis.zone}'"
          "uci set firewall.aegis_openhab.dest='${networks.forge.zone}'"
          "uci set firewall.aegis_openhab.dest_ip='${services.openhab.ip}'"
          "uci set firewall.aegis_openhab.dest_port='${toString services.openhab.ports.http} ${toString services.openhab.ports.https}'"
          "uci set firewall.aegis_openhab.proto='tcp'"
          "uci set firewall.aegis_openhab.family='ipv4'"
          "uci set firewall.aegis_openhab.target='ACCEPT'"
        ];

        allowAegisFrigate = [
          "uci set firewall.aegis_frigate=rule"
          "uci set firewall.aegis_frigate.name='Allow-Aegis-Frigate'"
          "uci set firewall.aegis_frigate.src='${networks.aegis.zone}'"
          "uci set firewall.aegis_frigate.dest='${networks.forge.zone}'"
          "uci set firewall.aegis_frigate.dest_ip='${services.frigate.ip}'"
          "uci set firewall.aegis_frigate.dest_port='${toString services.frigate.ports.http}'"
          "uci set firewall.aegis_frigate.proto='tcp'"
          "uci set firewall.aegis_frigate.family='ipv4'"
          "uci set firewall.aegis_frigate.target='ACCEPT'"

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
        allowAegisSSHToMnemon
        allowAegisHomeAssistant
        allowAegisOpenhab
        allowAegisFrigate
      ];
  };
}
