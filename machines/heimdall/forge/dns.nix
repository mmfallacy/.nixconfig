{ config, ... }:
let
  inherit (config.flake.constants.services) haos openhab frigate;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      "uci set dhcp.mnemon_haos_internal=domain"
      "uci set dhcp.mnemon_haos_internal.name='${haos.domain}'"
      "uci set dhcp.mnemon_haos_internal.ip='${haos.ip}'"
      "uci commit dhcp"
      "uci set dhcp.mnemon_openhab_internal=domain"
      "uci set dhcp.mnemon_openhab_internal.name='${openhab.domain}'"
      "uci set dhcp.mnemon_openhab_internal.ip='${openhab.ip}'"
      "uci commit dhcp"
      "uci set dhcp.mnemon_frigate_internal=domain"
      "uci set dhcp.mnemon_frigate_internal.name='${frigate.domain}'"
      "uci set dhcp.mnemon_frigate_internal.ip='${frigate.ip}'"
      "uci commit dhcp"
    ];
  };
}
