{ config, ... }:
let
  inherit (config.flake.constants.networks) loki;
  inherit (config.flake.constants.services) agentzero hermes openclaw;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      "uci set dhcp.loki=dhcp"
      "uci set dhcp.loki.interface='${loki.name}'"
      "uci set dhcp.loki.start='100'"
      "uci set dhcp.loki.limit='150'"
      "uci set dhcp.loki.leasetime='12h'"
      "uci set dhcp.loki.ignore='0'"
      "uci set dhcp.loki.ra='disabled'"
      "uci set dhcp.loki.dhcpv6='disabled'"
      "uci set dhcp.loki.ndp='disabled'"

      "uci set dhcp.${openclaw.name}=host"
      "uci set dhcp.${openclaw.name}.name='${openclaw.name}'"
      "uci set dhcp.${openclaw.name}.mac='${openclaw.mac}'"
      "uci set dhcp.${openclaw.name}.ip='${openclaw.ip}'"

      "uci set dhcp.${hermes.name}=host"
      "uci set dhcp.${hermes.name}.name='${hermes.name}'"
      "uci set dhcp.${hermes.name}.mac='${hermes.mac}'"
      "uci set dhcp.${hermes.name}.ip='${hermes.ip}'"
      "uci set dhcp.${hermes.name}.dns='1'"

      "uci set dhcp.${agentzero.name}=host"
      "uci set dhcp.${agentzero.name}.name='${agentzero.name}'"
      "uci set dhcp.${agentzero.name}.mac='${agentzero.mac}'"
      "uci set dhcp.${agentzero.name}.ip='${agentzero.ip}'"
      "uci set dhcp.${agentzero.name}.dns='1'"
      "uci commit dhcp"
    ];
  };
}
