{ config, ... }:
let
  inherit (config.flake.constants.services) gateway openclaw;
in
{
  flake.nuciConfigs.heimdall.uci.rawUci = [
    # Both names reach Mnemon's TLS/redirect gateway, not the guest directly.
    "uci set dhcp.mnemon_openclaw_internal=domain"
    "uci set dhcp.mnemon_openclaw_internal.name='${openclaw.domain}'"
    "uci set dhcp.mnemon_openclaw_internal.ip='${gateway.ip}'"
    "uci set dhcp.mnemon_openclaw_short=domain"
    "uci set dhcp.mnemon_openclaw_short.name='${openclaw.shortDomain}'"
    "uci set dhcp.mnemon_openclaw_short.ip='${gateway.ip}'"
    "uci commit dhcp"
  ];
}
