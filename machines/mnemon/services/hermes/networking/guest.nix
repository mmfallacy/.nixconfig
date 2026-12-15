{ config, ... }:
let
  inherit (config.flake.constants.services) gateway hermes;
  tapInterface = "tap-${hermes.name}";
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    networking.nftables.enable = true;

    # Only Mnemon's gateway may reach the Webapp on the guest network.
    networking.firewall.extraInputRules = ''
      ip saddr ${gateway.ip}/32 tcp dport ${toString hermes.ports.http} accept
    '';

    microvm.interfaces = [
      {
        type = "tap";
        id = tapInterface;
        mac = hermes.mac;
      }
    ];

    networking.useDHCP = false;
    networking.enableIPv6 = false;

    systemd.network.enable = true;
    systemd.network.networks."10-loki" = {
      matchConfig.MACAddress = hermes.mac;
      networkConfig = {
        DHCP = "ipv4";
        LinkLocalAddressing = "no";
        IPv6AcceptRA = false;
      };
      dhcpV4Config.ClientIdentifier = "mac";
    };
  };
}
