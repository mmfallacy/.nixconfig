{ config, ... }:
# DISCLAIMER: This is not an elegant solution.
# This just makes it easier for me to expose WSL VMs to the Heimdall-Aegis network
# as we are having issues due to the topology that goes through Windows
# Correct solution is to introduce another tunnel from Heimdall to WSL VMs via something
# like WireGuard, and not reuse our remote-access VPN via NetBird
{
  flake.infrastructureConfig.netbird.resource = {
    netbird_network.wsl.name = "wsl";

    # Assign wsl_router peers as wsl network gateways
    netbird_network_router.wsl_libvirt_gateway = {
      network_id = "\${netbird_network.wsl.id}";
      peer_groups = [ "\${netbird_group.wsl_router.id}" ];
      masquerade = true;
      enabled = true;
    };

    # The destination group for the VM subnet
    netbird_network_resource.wsl_libvirt_subnet = {
      network_id = "\${netbird_network.wsl.id}";
      name = "wsl-vms";
      address = config.flake.constants.networks.wsl-vms.subnet;
      groups = [ "\${netbird_group.wsl_vms.id}" ];
      enabled = true;
    };
  };
}
