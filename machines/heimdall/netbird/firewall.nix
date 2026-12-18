{ config, ... }:
let
  inherit (config.flake.constants.hosts) mnemon;
  inherit (config.flake.constants.networks) forge;
  inherit (config.flake.constants.services) gateway;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      "uci set firewall.netbird_management=rule"
      "uci set firewall.netbird_management.name='Allow-NetBird-Router-Management'"
      "uci set firewall.netbird_management.src='netbird'"
      "uci set firewall.netbird_management.proto='tcp'"
      "uci set firewall.netbird_management.dest_port='22 80 443'"
      "uci set firewall.netbird_management.target='ACCEPT'"

      "uci set firewall.netbird_gateway=rule"
      "uci set firewall.netbird_gateway.name='Allow-NetBird-Mnemon'"
      "uci set firewall.netbird_gateway.src='netbird'"
      "uci set firewall.netbird_gateway.dest='${forge.zone}'"
      "uci set firewall.netbird_gateway.dest_ip='${gateway.ip}'"
      "uci set firewall.netbird_gateway.proto='tcp'"
      "uci set firewall.netbird_gateway.dest_port='${toString mnemon.ports.ssh} ${toString gateway.ports.https}'"
      "uci set firewall.netbird_gateway.target='ACCEPT'"
    ];
  };
}
