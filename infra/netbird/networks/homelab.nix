{
  flake.infrastructureConfig.netbird.resource = {
    netbird_network.homelab.name = "homelab";

    netbird_network_router.homelab = {
      network_id = "\${netbird_network.homelab.id}";
      peer_groups = [ "\${netbird_group.routers.id}" ];
      masquerade = true;
      enabled = true;
    };
  };
}
