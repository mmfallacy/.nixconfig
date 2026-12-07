{ config, ... }:
let
  trunk = config.flake.constants.networks.br-trunk;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      # Reserve LAN1 for the shared Forge/Loki trunk.
      "uci add_list network.@device[0].ports='${trunk.port}'"
      "uci del_list network.@device[0].ports='${trunk.port}'"

      "uci set network.trunk_dev=device"
      "uci set network.trunk_dev.name='${trunk.name}'"
      "uci set network.trunk_dev.type='bridge'"
      "uci set network.trunk_dev.vlan_filtering='1'"
      "uci del_list network.trunk_dev.ports='${trunk.port}'"
      "uci add_list network.trunk_dev.ports='${trunk.port}'"
      "uci commit network"
    ];
  };
}
