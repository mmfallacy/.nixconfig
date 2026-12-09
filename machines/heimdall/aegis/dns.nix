{ config, ... }:
let
  inherit (config.flake.constants.hosts) heimdall;
  inherit (config.flake.constants.services) gateway;
in
{
  flake.nuciConfigs.heimdall = {
    # Keep the existing DHCP and dnsmasq sections intact.
    uci.rawUci = [
      # Canonical hostname.
      "uci set dhcp.heimdall_internal=domain"
      "uci set dhcp.heimdall_internal.name='${heimdall.domain}'"
      "uci set dhcp.heimdall_internal.ip='${gateway.ip}'"

      # Short alias reaches the gateway's redirect-only virtual host.
      "uci set dhcp.heimdall_short=domain"
      "uci set dhcp.heimdall_short.name='${heimdall.shortDomain}'"
      "uci set dhcp.heimdall_short.ip='${gateway.ip}'"

      "uci commit dhcp"
    ];
  };
}
