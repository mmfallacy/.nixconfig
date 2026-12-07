{ config, ... }:
let
  inherit (config.flake.constants.hosts) mnemon;
in
{
  flake.nixosMachineModules.mnemon-hypervisor =
    { lib, ... }:
    let
      ethernet = {
        name = mnemon.networking.interface;
        mac = mnemon.mac;
      };

      bridge = {
        name = mnemon.networking.bridge;
        mac = ethernet.mac;
      };
    in
    {
      networking.networkmanager.enable = lib.mkForce false;
      networking.useNetworkd = true;
      networking.useDHCP = false;
      services.resolved.enable = true;

      systemd.network.networks."10-lan" = {
        matchConfig.Name = ethernet.name;
        networkConfig = {
          Bridge = bridge.name;
          DHCP = "no";
          LinkLocalAddressing = "no";
          IPv6AcceptRA = false;
        };
        linkConfig.RequiredForOnline = "enslaved";
      };

      systemd.network.netdevs."20-iot" = {
        netdevConfig = {
          Kind = "bridge";
          Name = bridge.name;
          MACAddress = bridge.mac;
        };
      };

      systemd.network.networks."20-iot" = {
        matchConfig.Name = bridge.name;
        networkConfig = {
          DHCP = "ipv4";
          LinkLocalAddressing = "no";
          IPv6AcceptRA = false;
        };
        dhcpV4Config.ClientIdentifier = "mac";
        linkConfig = {
          RequiredForOnline = "routable";
          RequiredFamilyForOnline = "ipv4";
        };
      };
    };
}
