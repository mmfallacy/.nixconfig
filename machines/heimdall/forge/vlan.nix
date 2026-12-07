{ config, ... }:
let
  inherit (config.flake.constants.networks) forge;
  trunk = config.flake.constants.networks.br-trunk;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      # Forge remains native (untagged) on the trunk to Mnemon.
      "uci set network.forge_vlan=bridge-vlan"
      "uci set network.forge_vlan.device='${trunk.name}'"
      "uci set network.forge_vlan.vlan='${toString trunk.forge.vlan}'"
      "uci del_list network.forge_vlan.ports='${trunk.port}:u*'"
      "uci add_list network.forge_vlan.ports='${trunk.port}:u*'"

      "uci set network.${forge.name}=interface"
      "uci set network.${forge.name}.device='${trunk.name}.${toString trunk.forge.vlan}'"
      "uci set network.${forge.name}.proto='static'"
      "uci set network.${forge.name}.ipaddr='${forge.gateway}'"
      "uci set network.${forge.name}.netmask='${forge.netmask}'"
      "uci commit network"
    ];
  };
}
