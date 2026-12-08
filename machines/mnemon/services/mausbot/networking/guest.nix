{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
  tapInterface = "tap-${mausbot.name}";
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config = {
    microvm.interfaces = [
      {
        type = "tap";
        id = tapInterface;
        mac = mausbot.mac;
      }
    ];

    networking.useDHCP = false;
    networking.enableIPv6 = false;

    systemd.network.enable = true;
    systemd.network.networks."10-loki" = {
      matchConfig.MACAddress = mausbot.mac;
      networkConfig = {
        DHCP = "ipv4";
        LinkLocalAddressing = "no";
        IPv6AcceptRA = false;
      };
      dhcpV4Config.ClientIdentifier = "mac";
    };
  };
}
