{ config, ... }:
let
  inherit (config.flake.constants.hosts) mnemon;
in
{
  flake.nixosMachineModules.mnemon-hypervisor =
    { lib, ... }:
    {
      # Use systemd-networkd for host networking and systemd-resolved for DNS.
      networking.networkmanager.enable = lib.mkForce false;
      networking.useNetworkd = true;
      networking.useDHCP = false;
      services.resolved.enable = true;

      # Setup main network interface without assigning mnemon an IP.
      systemd.network.networks."10-${mnemon.networking.interface}" = {
        matchConfig.Name = mnemon.networking.interface;
        networkConfig = {
          DHCP = "no";
          LinkLocalAddressing = "no";
          IPv6AcceptRA = false;
        };
        linkConfig.RequiredForOnline = "enslaved";
      };
    };
}
