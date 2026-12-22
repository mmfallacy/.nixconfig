{
  flake.infrastructureConfig.netbird.resource.netbird_policy.heimdall_to_wsl_vms = {
    name = "homelab-router-wsl-vms";
    enabled = true;
    rule = [
      {
        name = "Allow Heimdall to reach WSL VMs";
        sources = [ "\${netbird_group.routers.id}" ];
        destinations = [ "\${netbird_group.wsl_vms.id}" ];
        enabled = true;
        action = "accept";
        protocol = "all";
        bidirectional = true;
      }
    ];
  };
}
