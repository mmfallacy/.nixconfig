{ config, ... }:
let
  inherit (config.flake.constants.hosts) mnemon;
  forgeBridge = mnemon.networking.bridges.forge;
in
{
  flake.nixosMachineModules.mnemon-hypervisor = {
    # Create the Forge virtual bridge, retaining Mnemon's MAC for DHCP.
    systemd.network.netdevs."20-${forgeBridge}" = {
      netdevConfig = {
        Kind = "bridge";
        Name = forgeBridge;
        MACAddress = mnemon.mac;
      };
    };

    # Let mnemon get its IP through the bridge instead of main network interface.
    # Otherwise, mnemon -> internal services might fail as we take note of main interface as the recipient for requests in the subnet
    systemd.network.networks."20-${forgeBridge}" = {
      matchConfig.Name = forgeBridge;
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

    # Attach Mnemon's physical uplink to Forge for untagged traffic.
    systemd.network.networks."10-${mnemon.networking.interface}".networkConfig.Bridge = forgeBridge;
  };
}
