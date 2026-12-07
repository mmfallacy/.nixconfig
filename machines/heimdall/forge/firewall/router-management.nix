{ config, ... }:
let
  inherit (config.flake.constants.hosts) mnemon;
  inherit (config.flake.constants.networks) forge;
in
{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    # Keep router management after LAN access and before the final commit.
    uci.rawUci = lib.mkOrder 1100 [
      "uci set firewall.forge_mnemon_management=rule"
      "uci set firewall.forge_mnemon_management.name='Allow-Mnemon-Management-Forge'"
      "uci set firewall.forge_mnemon_management.src='${forge.zone}'"
      "uci set firewall.forge_mnemon_management.src_ip='${mnemon.ip}'"
      "uci set firewall.forge_mnemon_management.src_mac='${mnemon.mac}'"
      "uci set firewall.forge_mnemon_management.dest_ip='${forge.gateway}'"
      "uci set firewall.forge_mnemon_management.dest_port='22 80 443'"
      "uci set firewall.forge_mnemon_management.proto='tcp'"
      "uci set firewall.forge_mnemon_management.family='ipv4'"
      "uci set firewall.forge_mnemon_management.target='ACCEPT'"
    ];
  };
}
