{ config, ... }:
let
  inherit (config.flake.constants.hosts) heimdall;
  inherit (config.flake.constants.services) gateway;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      # Disable automated heimdall DNS entry. We'll use shortname alias instead.
      "uci set dhcp.@dnsmasq[0].add_local_fqdn='0'"

      "uci set dhcp.heimdall_internal=domain"
      "uci set dhcp.heimdall_internal.name='${heimdall.domain}'"
      "uci set dhcp.heimdall_internal.ip='${gateway.ip}'"

      "uci set dhcp.heimdall_short=domain"
      "uci set dhcp.heimdall_short.name='${heimdall.shortDomain}'"
      "uci set dhcp.heimdall_short.ip='${gateway.ip}'"

      "uci commit dhcp"
    ];
  };
}
