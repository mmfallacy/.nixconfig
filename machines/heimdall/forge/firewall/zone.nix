{ config, ... }:
let
  inherit (config.flake.constants.networks) forge;
in
{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    uci.rawUci = lib.mkBefore [
      "uci set firewall.forge=zone"
      "uci set firewall.forge.name='${forge.zone}'"
      "uci set firewall.forge.network='${forge.name}'"
      "uci set firewall.forge.input='REJECT'"
      "uci set firewall.forge.output='ACCEPT'"
      "uci set firewall.forge.forward='REJECT'"

      "uci set firewall.forge_wan=forwarding"
      "uci set firewall.forge_wan.src='${forge.zone}'"
      "uci set firewall.forge_wan.dest='wan'"

      "uci set firewall.forge_dns=rule"
      "uci set firewall.forge_dns.name='Allow-DNS-Forge'"
      "uci set firewall.forge_dns.src='${forge.zone}'"
      "uci set firewall.forge_dns.dest_port='53'"
      "uci set firewall.forge_dns.proto='tcp udp'"
      "uci set firewall.forge_dns.target='ACCEPT'"

      "uci set firewall.forge_dhcp=rule"
      "uci set firewall.forge_dhcp.name='Allow-DHCP-Forge'"
      "uci set firewall.forge_dhcp.src='${forge.zone}'"
      "uci set firewall.forge_dhcp.dest_port='67'"
      "uci set firewall.forge_dhcp.proto='udp'"
      "uci set firewall.forge_dhcp.family='ipv4'"
      "uci set firewall.forge_dhcp.target='ACCEPT'"
    ];
  };
}
