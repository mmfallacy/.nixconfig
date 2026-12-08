{ config, ... }:
let
  inherit (config.flake.constants.networks) loki;
  trunk = config.flake.constants.networks.br-trunk;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      # Loki is tagged on LAN1; Forge remains untagged.
      "uci set network.loki_vlan=bridge-vlan"
      "uci set network.loki_vlan.device='${trunk.name}'"
      "uci set network.loki_vlan.vlan='${toString trunk.loki.vlan}'"
      "uci del_list network.loki_vlan.ports='${trunk.port}:t'"
      "uci add_list network.loki_vlan.ports='${trunk.port}:t'"

      "uci set network.${loki.name}=interface"
      "uci set network.${loki.name}.device='${trunk.name}.${toString trunk.loki.vlan}'"
      "uci set network.${loki.name}.proto='static'"
      "uci set network.${loki.name}.ipaddr='${loki.gateway}'"
      "uci set network.${loki.name}.netmask='${loki.netmask}'"
      "uci set network.${loki.name}.ipv6='0'"
      "uci set network.${loki.name}.delegate='0'"
      "uci commit network"
    ];
  };
}
