{
  flake.infrastructureConfig.netbird.resource.netbird_group = {
    admin.name = "homelab-admin";
    services.name = "homelab-services";
    routers.name = "homelab-router";
    wsl_router.name = "wsl-router";
    wsl_vms.name = "wsl-vms";
    gateway.name = "homelab-gateway";
    frigate.name = "homelab-frigate";
  };
}
