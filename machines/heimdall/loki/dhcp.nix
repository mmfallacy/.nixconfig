{ config, ... }:
let
  inherit (config.flake.constants.networks) loki;
  inherit (config.flake.constants.services) mausbot openclaw;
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

      # Keep Mausbot's reserved address outside the dynamic pool.
      "uci set dhcp.${mausbot.name}=host"
      "uci set dhcp.${mausbot.name}.name='${mausbot.name}'"
      "uci set dhcp.${mausbot.name}.mac='${mausbot.mac}'"
      "uci set dhcp.${mausbot.name}.ip='${mausbot.ip}'"
      "uci set dhcp.${mausbot.name}.dns='1'"

      "uci set dhcp.${openclaw.name}=host"
      "uci set dhcp.${openclaw.name}.name='${openclaw.name}'"
      "uci set dhcp.${openclaw.name}.mac='${openclaw.mac}'"
      "uci set dhcp.${openclaw.name}.ip='${openclaw.ip}'"
      "uci commit dhcp"
    ];
  };
}
