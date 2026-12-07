{ config, ... }:
let
  inherit (config.flake.constants) hosts services networks;
in
{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    uci.rawUci =
      let
        entries = [
          hosts.mnemon
          services.haos
          services.openhab
          services.frigate
        ];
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
        "uci set dhcp.forge=dhcp"
        "uci set dhcp.forge.interface='${networks.forge.name}'"
        "uci set dhcp.forge.start='100'"
        "uci set dhcp.forge.limit='150'"
        "uci set dhcp.forge.leasetime='12h'"

        reservations

        "uci commit dhcp"
      ];
  };
}
