{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero gateway hermes openclaw;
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

    "uci set dhcp.mnemon_hermes_internal=domain"
    "uci set dhcp.mnemon_hermes_internal.name='${hermes.domain}'"
    "uci set dhcp.mnemon_hermes_internal.ip='${gateway.ip}'"
    "uci set dhcp.mnemon_hermes_short=domain"
    "uci set dhcp.mnemon_hermes_short.name='${hermes.shortDomain}'"
    "uci set dhcp.mnemon_hermes_short.ip='${gateway.ip}'"

    "uci set dhcp.mnemon_agentzero_internal=domain"
    "uci set dhcp.mnemon_agentzero_internal.name='${agentzero.domain}'"
    "uci set dhcp.mnemon_agentzero_internal.ip='${gateway.ip}'"
    "uci set dhcp.mnemon_agentzero_short=domain"
    "uci set dhcp.mnemon_agentzero_short.name='${agentzero.shortDomain}'"
    "uci set dhcp.mnemon_agentzero_short.ip='${gateway.ip}'"
    "uci commit dhcp"
  ];
}
