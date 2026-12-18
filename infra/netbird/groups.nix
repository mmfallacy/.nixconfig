{
  flake.infrastructureConfig.netbird.resource.netbird_group = {
    admin.name = "homelab-admin";
    services.name = "homelab-services";
    routers.name = "homelab-router";
    gateway.name = "homelab-gateway";
    frigate.name = "homelab-frigate";
  };
}
