{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    # Rune is camera-only Wi-Fi; LAN 1 belongs to Forge.
    uci.rawUci =
      let
        bridge = [
          "uci set network.rune_dev=device"
          "uci set network.rune_dev.name='br-rune'"
          "uci set network.rune_dev.type='bridge'"
        ];

        interface = [
          "uci set network.rune=interface"
          "uci set network.rune.device='br-rune'"
          "uci set network.rune.proto='static'"
          "uci set network.rune.ipaddr='192.168.30.1'"
          "uci set network.rune.netmask='255.255.255.0'"
        ];

        wireless = [
          "uci set wireless.rune=wifi-iface"
          "uci set wireless.rune.device='radio0'"
          "uci set wireless.rune.disabled='0'"
          "uci set wireless.rune.network='rune'"
          "uci set wireless.rune.mode='ap'"
          "uci set wireless.rune.ssid='Heimdall-Rune'"
          "uci set wireless.rune.encryption='psk2'"
          "uci set wireless.rune.key='Tried4-Unnamed3-Armless2-Wrath4'"
          "uci set wireless.rune.isolate='1'"
        ];
      in
      lib.flatten [
        bridge
        interface
        "uci commit network"

        wireless
        "uci commit wireless"
      ];
  };
}
