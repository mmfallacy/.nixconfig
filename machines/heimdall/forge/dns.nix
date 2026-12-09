{ config, ... }:
let
  inherit (config.flake.constants.services) gateway haos openhab frigate mausbot;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      # Canonical hostnames.
      "uci set dhcp.mnemon_haos_internal=domain"
      "uci set dhcp.mnemon_haos_internal.name='${haos.domain}'"
      "uci set dhcp.mnemon_haos_internal.ip='${gateway.ip}'"
      "uci set dhcp.mnemon_openhab_internal=domain"
      "uci set dhcp.mnemon_openhab_internal.name='${openhab.domain}'"
      "uci set dhcp.mnemon_openhab_internal.ip='${gateway.ip}'"
      "uci set dhcp.mnemon_frigate_internal=domain"
      "uci set dhcp.mnemon_frigate_internal.name='${frigate.domain}'"
      "uci set dhcp.mnemon_frigate_internal.ip='${gateway.ip}'"
      "uci set dhcp.mnemon_mausbot_internal=domain"
      "uci set dhcp.mnemon_mausbot_internal.name='${mausbot.domain}'"
      "uci set dhcp.mnemon_mausbot_internal.ip='${gateway.ip}'"

      # Short aliases reach the gateway's redirect-only virtual hosts.
      "uci set dhcp.mnemon_openhab_short=domain"
      "uci set dhcp.mnemon_openhab_short.name='${openhab.shortDomain}'"
      "uci set dhcp.mnemon_openhab_short.ip='${gateway.ip}'"
      "uci set dhcp.mnemon_frigate_short=domain"
      "uci set dhcp.mnemon_frigate_short.name='${frigate.shortDomain}'"
      "uci set dhcp.mnemon_frigate_short.ip='${gateway.ip}'"
      "uci set dhcp.mnemon_mausbot_short=domain"
      "uci set dhcp.mnemon_mausbot_short.name='${mausbot.shortDomain}'"
      "uci set dhcp.mnemon_mausbot_short.ip='${gateway.ip}'"

      "uci commit dhcp"
    ];
  };
}
