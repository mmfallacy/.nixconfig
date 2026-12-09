{ config, ... }:
let
  inherit (config.flake.constants.hosts) heimdall;
  inherit (config.flake.constants.services) gateway;
in
{
  flake.nuciConfigs.heimdall = {
    # Keep the existing DHCP and dnsmasq sections intact.
    uci.rawUci = [
      "uci set dhcp.heimdall_internal=domain"
      "uci set dhcp.heimdall_internal.name='${heimdall.domain}'"
      "uci set dhcp.heimdall_internal.ip='${gateway.ip}'"
      "uci commit dhcp"
    ];
  };
}
