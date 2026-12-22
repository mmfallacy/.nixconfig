{ config, ... }:
let
  inherit (config.flake.constants.networks) aegis wsl-vms;
in
{
  flake.nuciConfigs.heimdall = {
    uci.packages = [ "netbird" ];

    # NetBird creates wt0 after enrollment and enforces peer group policies.
    # Match the device directly so netifd doesn't manage the tunnel.
    uci.rawUci = [
      "uci set firewall.netbird=zone"
      "uci set firewall.netbird.name='netbird'"
      "uci set firewall.netbird.device='wt0'"
      "uci set firewall.netbird.input='REJECT'"
      "uci set firewall.netbird.output='ACCEPT'"
      "uci set firewall.netbird.forward='REJECT'"
      "uci set firewall.netbird.masq='1'"
      "uci set firewall.netbird.masq_src='${aegis.subnet}'"
      "uci set firewall.netbird.masq_dest='${wsl-vms.subnet}'"
    ];
  };
}
