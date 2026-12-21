{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero gateway;
  tapInterface = "tap-${agentzero.name}";
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config = {
    networking.nftables.enable = true;
    networking.nftables.tables.agentzero = {
      family = "ip";
      # Allow only requests from gateway before podman networking rewrites destination
      content = ''
        chain prerouting {
          type filter hook prerouting priority -110; policy accept;
          ip daddr ${agentzero.ip} tcp dport ${toString agentzero.ports.http} ip saddr != ${gateway.ip} drop
        }
      '';
    };

    microvm.interfaces = [
      {
        type = "tap";
        id = tapInterface;
        mac = agentzero.mac;
      }
    ];

    networking.useDHCP = false;
    networking.enableIPv6 = false;

    systemd.network.enable = true;
    systemd.network.networks."10-loki" = {
      matchConfig.MACAddress = agentzero.mac;
      networkConfig = {
        DHCP = "ipv4";
        LinkLocalAddressing = "no";
        IPv6AcceptRA = false;
      };
      dhcpV4Config.ClientIdentifier = "mac";
    };
  };
}
