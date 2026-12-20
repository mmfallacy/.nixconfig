{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
  tapInterface = "tap-${agentzero.name}";
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config = {
    networking.nftables.enable = true;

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
