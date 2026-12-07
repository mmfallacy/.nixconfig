{ config, ... }:
let
  inherit (config.flake.constants.networks) forge;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      "uci set network.forge_dev=device"
      "uci set network.forge_dev.name='${forge.bridge}'"
      "uci set network.forge_dev.type='bridge'"
      "uci add_list network.forge_dev.ports='lan1'"

      "uci set network.${forge.name}=interface"
      "uci set network.${forge.name}.device='${forge.bridge}'"
      "uci set network.${forge.name}.proto='static'"
      "uci set network.${forge.name}.ipaddr='${forge.gateway}'"
      "uci set network.${forge.name}.netmask='${forge.netmask}'"
      "uci commit network"
    ];
  };
}
