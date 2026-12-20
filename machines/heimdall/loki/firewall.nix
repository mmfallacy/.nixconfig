{ config, ... }:
let
  inherit (config.flake.constants.hosts) mnemon;
  inherit (config.flake.constants.services) agentzero gateway hermes mausbot openclaw;
  inherit (config.flake.constants.networks) aegis forge loki;
in
{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    uci.rawUci =
      let
        forwarding = [
          "uci set firewall.loki_wan=forwarding"
          "uci set firewall.loki_wan.src='${loki.zone}'"
          "uci set firewall.loki_wan.dest='wan'"
          "uci set firewall.loki_wan.family='ipv4'"
        ];

        allowAegisICMP = [
          "uci set firewall.aegis_loki_icmp=rule"
          "uci set firewall.aegis_loki_icmp.name='Allow-Aegis-ICMP-To-Loki'"
          "uci set firewall.aegis_loki_icmp.src='${aegis.zone}'"
          "uci set firewall.aegis_loki_icmp.dest='${loki.zone}'"
          "uci set firewall.aegis_loki_icmp.proto='icmp'"
          "uci set firewall.aegis_loki_icmp.family='ipv4'"
          "uci set firewall.aegis_loki_icmp.target='ACCEPT'"
        ];

        allowDNS = [
          "uci set firewall.loki_dns=rule"
          "uci set firewall.loki_dns.name='Allow-DNS-Loki'"
          "uci set firewall.loki_dns.src='${loki.zone}'"
          "uci set firewall.loki_dns.dest_ip='${loki.gateway}'"
          "uci set firewall.loki_dns.dest_port='53'"
          "uci set firewall.loki_dns.proto='tcp udp'"
          "uci set firewall.loki_dns.family='ipv4'"
          "uci set firewall.loki_dns.target='ACCEPT'"
        ];

        allowDHCP = [
          "uci set firewall.loki_dhcp=rule"
          "uci set firewall.loki_dhcp.name='Allow-DHCP-Loki'"
          "uci set firewall.loki_dhcp.src='${loki.zone}'"
          "uci set firewall.loki_dhcp.dest_port='67'"
          "uci set firewall.loki_dhcp.proto='udp'"
          "uci set firewall.loki_dhcp.family='ipv4'"
          "uci set firewall.loki_dhcp.target='ACCEPT'"
        ];

        allowMnemonSSHToMausbot = [
          "uci set firewall.mnemon_mausbot_ssh=rule"
          "uci set firewall.mnemon_mausbot_ssh.name='Allow-Mnemon-SSH-To-Mausbot'"
          "uci set firewall.mnemon_mausbot_ssh.src='${forge.zone}'"
          "uci set firewall.mnemon_mausbot_ssh.src_ip='${mnemon.ip}'"
          "uci set firewall.mnemon_mausbot_ssh.src_mac='${mnemon.mac}'"
          "uci set firewall.mnemon_mausbot_ssh.dest='${loki.zone}'"
          "uci set firewall.mnemon_mausbot_ssh.dest_ip='${mausbot.ip}'"
          "uci set firewall.mnemon_mausbot_ssh.dest_port='22'"
          "uci set firewall.mnemon_mausbot_ssh.proto='tcp'"
          "uci set firewall.mnemon_mausbot_ssh.family='ipv4'"
          "uci set firewall.mnemon_mausbot_ssh.target='ACCEPT'"
        ];

        allowMnemonSSHToOpenclaw = [
          "uci set firewall.mnemon_openclaw_ssh=rule"
          "uci set firewall.mnemon_openclaw_ssh.name='Allow-Mnemon-SSH-To-OpenClaw'"
          "uci set firewall.mnemon_openclaw_ssh.src='${forge.zone}'"
          "uci set firewall.mnemon_openclaw_ssh.src_ip='${mnemon.ip}'"
          "uci set firewall.mnemon_openclaw_ssh.src_mac='${mnemon.mac}'"
          "uci set firewall.mnemon_openclaw_ssh.dest='${loki.zone}'"
          "uci set firewall.mnemon_openclaw_ssh.dest_ip='${openclaw.ip}'"
          "uci set firewall.mnemon_openclaw_ssh.dest_port='22'"
          "uci set firewall.mnemon_openclaw_ssh.proto='tcp'"
          "uci set firewall.mnemon_openclaw_ssh.family='ipv4'"
          "uci set firewall.mnemon_openclaw_ssh.target='ACCEPT'"
        ];

        allowMnemonSSHToHermes = [
          "uci set firewall.mnemon_hermes_ssh=rule"
          "uci set firewall.mnemon_hermes_ssh.name='Allow-Mnemon-SSH-To-Hermes'"
          "uci set firewall.mnemon_hermes_ssh.src='${forge.zone}'"
          "uci set firewall.mnemon_hermes_ssh.src_ip='${mnemon.ip}'"
          "uci set firewall.mnemon_hermes_ssh.src_mac='${mnemon.mac}'"
          "uci set firewall.mnemon_hermes_ssh.dest='${loki.zone}'"
          "uci set firewall.mnemon_hermes_ssh.dest_ip='${hermes.ip}'"
          "uci set firewall.mnemon_hermes_ssh.dest_port='22'"
          "uci set firewall.mnemon_hermes_ssh.proto='tcp'"
          "uci set firewall.mnemon_hermes_ssh.family='ipv4'"
          "uci set firewall.mnemon_hermes_ssh.target='ACCEPT'"
        ];

        allowMnemonSSHToAgentZero = [
          "uci set firewall.mnemon_agentzero_ssh=rule"
          "uci set firewall.mnemon_agentzero_ssh.name='Allow-Mnemon-SSH-To-AgentZero'"
          "uci set firewall.mnemon_agentzero_ssh.src='${forge.zone}'"
          "uci set firewall.mnemon_agentzero_ssh.src_ip='${mnemon.ip}'"
          "uci set firewall.mnemon_agentzero_ssh.src_mac='${mnemon.mac}'"
          "uci set firewall.mnemon_agentzero_ssh.dest='${loki.zone}'"
          "uci set firewall.mnemon_agentzero_ssh.dest_ip='${agentzero.ip}'"
          "uci set firewall.mnemon_agentzero_ssh.dest_port='22'"
          "uci set firewall.mnemon_agentzero_ssh.proto='tcp'"
          "uci set firewall.mnemon_agentzero_ssh.family='ipv4'"
          "uci set firewall.mnemon_agentzero_ssh.target='ACCEPT'"
        ];

        allowGatewayToMausbot = [
          "uci set firewall.gateway_mausbot=rule"
          "uci set firewall.gateway_mausbot.name='Allow-Gateway-To-Mausbot'"
          "uci set firewall.gateway_mausbot.src='${forge.zone}'"
          "uci set firewall.gateway_mausbot.src_ip='${gateway.ip}'"
          "uci set firewall.gateway_mausbot.src_mac='${mnemon.mac}'"
          "uci set firewall.gateway_mausbot.dest='${loki.zone}'"
          "uci set firewall.gateway_mausbot.dest_ip='${mausbot.ip}'"
          "uci set firewall.gateway_mausbot.dest_port='${toString mausbot.ports.http}'"
          "uci set firewall.gateway_mausbot.proto='tcp'"
          "uci set firewall.gateway_mausbot.family='ipv4'"
          "uci set firewall.gateway_mausbot.target='ACCEPT'"
        ];

        allowGatewayToOpenclaw = [
          "uci set firewall.gateway_openclaw=rule"
          "uci set firewall.gateway_openclaw.name='Allow-Gateway-To-OpenClaw'"
          "uci set firewall.gateway_openclaw.src='${forge.zone}'"
          "uci set firewall.gateway_openclaw.src_ip='${gateway.ip}'"
          "uci set firewall.gateway_openclaw.src_mac='${mnemon.mac}'"
          "uci set firewall.gateway_openclaw.dest='${loki.zone}'"
          "uci set firewall.gateway_openclaw.dest_ip='${openclaw.ip}'"
          "uci set firewall.gateway_openclaw.dest_port='${toString openclaw.ports.http}'"
          "uci set firewall.gateway_openclaw.proto='tcp'"
          "uci set firewall.gateway_openclaw.family='ipv4'"
          "uci set firewall.gateway_openclaw.target='ACCEPT'"
        ];

        allowGatewayToHermes = [
          "uci set firewall.gateway_hermes=rule"
          "uci set firewall.gateway_hermes.name='Allow-Gateway-To-Hermes'"
          "uci set firewall.gateway_hermes.src='${forge.zone}'"
          "uci set firewall.gateway_hermes.src_ip='${gateway.ip}'"
          "uci set firewall.gateway_hermes.src_mac='${mnemon.mac}'"
          "uci set firewall.gateway_hermes.dest='${loki.zone}'"
          "uci set firewall.gateway_hermes.dest_ip='${hermes.ip}'"
          "uci set firewall.gateway_hermes.dest_port='${toString hermes.ports.http}'"
          "uci set firewall.gateway_hermes.proto='tcp'"
          "uci set firewall.gateway_hermes.family='ipv4'"
          "uci set firewall.gateway_hermes.target='ACCEPT'"
        ];

        allowGatewayToAgentZero = [
          "uci set firewall.gateway_agentzero=rule"
          "uci set firewall.gateway_agentzero.name='Allow-Gateway-To-AgentZero'"
          "uci set firewall.gateway_agentzero.src='${forge.zone}'"
          "uci set firewall.gateway_agentzero.src_ip='${gateway.ip}'"
          "uci set firewall.gateway_agentzero.src_mac='${mnemon.mac}'"
          "uci set firewall.gateway_agentzero.dest='${loki.zone}'"
          "uci set firewall.gateway_agentzero.dest_ip='${agentzero.ip}'"
          "uci set firewall.gateway_agentzero.dest_port='${toString agentzero.ports.http}'"
          "uci set firewall.gateway_agentzero.proto='tcp'"
          "uci set firewall.gateway_agentzero.family='ipv4'"
          "uci set firewall.gateway_agentzero.target='ACCEPT'"
        ];

      in
      lib.flatten [
        "uci set firewall.loki=zone"
        "uci set firewall.loki.name='${loki.zone}'"
        "uci set firewall.loki.network='${loki.name}'"
        "uci set firewall.loki.input='REJECT'"
        "uci set firewall.loki.output='ACCEPT'"
        "uci set firewall.loki.forward='REJECT'"

        forwarding
        allowAegisICMP
        allowDNS
        allowDHCP
        allowMnemonSSHToMausbot
        allowMnemonSSHToOpenclaw
        allowMnemonSSHToHermes
        allowMnemonSSHToAgentZero
        allowGatewayToMausbot
        allowGatewayToOpenclaw
        allowGatewayToHermes
        allowGatewayToAgentZero

        "uci commit firewall"
      ];
  };
}
