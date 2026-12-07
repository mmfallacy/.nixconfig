{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      "uci set network.forge_dev=device"
      "uci set network.forge_dev.name='br-forge'"
      "uci set network.forge_dev.type='bridge'"
      "uci add_list network.forge_dev.ports='lan1'"

      "uci set network.forge=interface"
      "uci set network.forge.device='br-forge'"
      "uci set network.forge.proto='static'"
      "uci set network.forge.ipaddr='192.168.20.1'"
      "uci set network.forge.netmask='255.255.255.0'"
      "uci commit network"
    ];
  };
}
