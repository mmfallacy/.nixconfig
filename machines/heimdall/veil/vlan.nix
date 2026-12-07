{ config, ... }:
let
  inherit (config.flake.constants.networks) veil;
in
{
  flake.nuciConfigs.heimdall = {
    # Wi-Fi-only guest network: no tagged wired ports or changes to br-lan.
    uci.rawUci = [
      "uci set network.veil_dev=device"
      "uci set network.veil_dev.name='${veil.bridge}'"
      "uci set network.veil_dev.type='bridge'"
      "uci set network.${veil.name}=interface"
      "uci set network.${veil.name}.device='${veil.bridge}'"
      "uci set network.${veil.name}.proto='static'"
      "uci set network.${veil.name}.ipaddr='${veil.gateway}'"
      "uci set network.${veil.name}.netmask='${veil.netmask}'"
      "uci commit network"

      "uci set wireless.veil=wifi-iface"
      "uci set wireless.veil.device='radio0'"
      "uci set wireless.veil.disabled='0'"
      "uci set wireless.veil.network='${veil.name}'"
      "uci set wireless.veil.mode='ap'"
      "uci set wireless.veil.ssid='${veil.ssid}'"
      "uci set wireless.veil.encryption='sae-mixed'"
      "uci set wireless.veil.key='Patronage6-Uncrushed1'"
      "uci commit wireless"
    ];
  };
}
