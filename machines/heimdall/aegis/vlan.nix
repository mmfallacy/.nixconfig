{ config, lib, ... }:
let
  inherit (config.flake.constants.networks) aegis;
  wifiPassword = "Tucking6-Onscreen7";
in
{
  flake.nuciConfigs.heimdall = {
    uci.packages = [ "usteer" ];

    uci.settings.usteer.usteer = [
      {
        _type = "usteer";
        network = aegis.name;
        roam_scan_snr = -65;
        signal_diff_threshold = 8;
        band_steering_interval = 120000;
        ssid_list = [ aegis.ssid ];
      }
    ];

    # Aegis stays on the existing untagged LAN and wired ports.
    uci.rawUci =
      lib.concatMap
        (
          radio:
          let
            iface = "default_${radio}";
          in
          [
            "uci set wireless.${iface}=wifi-iface"
            "uci set wireless.${iface}.wmm='1'"
            "uci set wireless.${iface}.device='${radio}'"
            "uci set wireless.${iface}.disabled='0'"
            "uci set wireless.${iface}.hidden='1'"
            "uci set wireless.${iface}.network='${aegis.name}'"
            "uci set wireless.${iface}.mode='ap'"
            "uci set wireless.${iface}.ssid='${aegis.ssid}'"
            "uci set wireless.${iface}.encryption='sae-mixed'"
            "uci set wireless.${iface}.key='${wifiPassword}'"
            "uci set wireless.${iface}.bss_transition='1'"
            "uci set wireless.${iface}.ieee80211k='1'"
          ]
        )
        [
          "radio0"
          "radio1"
        ]
      ++ [ "uci commit wireless" ];
  };
}
