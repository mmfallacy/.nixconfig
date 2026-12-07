{ config, ... }:
let
  inherit (config.flake.constants) cameras networks;
in
{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    uci.rawUci =
      let
        entries = builtins.attrValues cameras;
        reservations = lib.concatMap (
          { name, mac, ip, ... }:
          let
            section = lib.replaceStrings [ "-" ] [ "_" ] name;
          in
          [
            "uci set dhcp.${section}=host"
            "uci set dhcp.${section}.name='${name}'"
            "uci set dhcp.${section}.mac='${mac}'"
            "uci set dhcp.${section}.ip='${ip}'"
            "uci set dhcp.${section}.dns='1'"
          ]
        ) entries;
      in
      lib.flatten [
        "uci set dhcp.rune=dhcp"
        "uci set dhcp.rune.interface='${networks.rune.name}'"
        "uci set dhcp.rune.start='100'"
        "uci set dhcp.rune.limit='150'"
        "uci set dhcp.rune.leasetime='12h'"

        reservations

        "uci commit dhcp"
      ];
  };
}
