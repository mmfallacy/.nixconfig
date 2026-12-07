{ config, ... }:
let
  inherit (config.flake.constants) cameras networks;
  inherit (config.flake.constants.services) frigate;
in
{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    uci.rawUci =
      let
        entries = builtins.attrValues cameras;
      in
      lib.concatMap (
        camera:
        let
          section = "forge_frigate_${lib.replaceStrings [ "-" ] [ "_" ] camera.name}";
        in
        [
          "uci set firewall.${section}=rule"
          "uci set firewall.${section}.name='Allow-Frigate-RTSP-${camera.name}'"
          "uci set firewall.${section}.src='${networks.forge.zone}'"
          "uci set firewall.${section}.src_ip='${frigate.ip}'"
          "uci set firewall.${section}.dest='${networks.rune.zone}'"
          "uci set firewall.${section}.dest_ip='${camera.ip}'"
          "uci set firewall.${section}.dest_port='${toString camera.rtspPort}'"
          "uci set firewall.${section}.proto='tcp'"
          "uci set firewall.${section}.family='ipv4'"
          "uci set firewall.${section}.target='ACCEPT'"
        ]
      ) entries;
  };
}
