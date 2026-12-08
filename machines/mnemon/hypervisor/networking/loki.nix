{ config, ... }:
let
  inherit (config.flake.constants.hosts) mnemon;
  lokiBridge = mnemon.networking.bridges.loki;
  trunk = config.flake.constants.networks.br-trunk;
  vlanInterface = "${mnemon.networking.interface}.${toString trunk.loki.vlan}";
in
{
  flake.nixosMachineModules.mnemon-hypervisor = {
    # Create new loki virtual bridge
    systemd.network.netdevs."30-${lokiBridge}" = {
      netdevConfig = {
        Kind = "bridge";
        Name = lokiBridge;
      };
    };

    systemd.network.networks."30-${lokiBridge}" = {
      matchConfig.Name = lokiBridge;
      networkConfig = {
        DHCP = "no";
        LinkLocalAddressing = "no";
        IPv6AcceptRA = false;
      };
      linkConfig.RequiredForOnline = "no";
    };

    # Segment mnemon's network interface for tagged loki VLAN and connect to virtual bridge
    systemd.network.netdevs."20-${vlanInterface}" = {
      netdevConfig = {
        Kind = "vlan";
        Name = vlanInterface;
      };
      vlanConfig.Id = trunk.loki.vlan;
    };
    systemd.network.networks."20-${vlanInterface}" = {
      matchConfig.Name = vlanInterface;
      networkConfig = {
        Bridge = lokiBridge;
        DHCP = "no";
        LinkLocalAddressing = "no";
        IPv6AcceptRA = false;
      };
      linkConfig.RequiredForOnline = "no";
    };

    # Attach segment to main mnemon network interface
    systemd.network.networks."10-${mnemon.networking.interface}".vlan = [ vlanInterface ];
  };
}
