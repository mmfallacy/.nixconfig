{ config, ... }:
let
  inherit (config.flake.constants.services) gateway haos openhab frigate mausbot;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      "uci set dhcp.mnemon_haos_internal=domain"
      "uci set dhcp.mnemon_haos_internal.name='${haos.domain}'"
      "uci set dhcp.mnemon_haos_internal.ip='${gateway.ip}'"
      "uci commit dhcp"
      "uci set dhcp.mnemon_openhab_internal=domain"
      "uci set dhcp.mnemon_openhab_internal.name='${openhab.domain}'"
      "uci set dhcp.mnemon_openhab_internal.ip='${gateway.ip}'"
      "uci commit dhcp"
      "uci set dhcp.mnemon_frigate_internal=domain"
      "uci set dhcp.mnemon_frigate_internal.name='${frigate.domain}'"
      "uci set dhcp.mnemon_frigate_internal.ip='${gateway.ip}'"
      "uci commit dhcp"
      "uci set dhcp.mnemon_mausbot_internal=domain"
      "uci set dhcp.mnemon_mausbot_internal.name='${mausbot.domain}'"
      "uci set dhcp.mnemon_mausbot_internal.ip='${gateway.ip}'"
      "uci commit dhcp"
    ];
  };
}
