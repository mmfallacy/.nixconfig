{ config, ... }:
let
  inherit (config.flake.constants.services) gateway;
in
{
  flake.infrastructureConfig.netbird.resource = {
    netbird_network_resource.gateway = {
      network_id = "\${netbird_network.homelab.id}";
      name = "homelab-gateway";
      address = "${gateway.ip}/32";
      groups = [ "\${netbird_group.gateway.id}" ];
      enabled = true;
    };

    netbird_policy.gateway = {
      name = "homelab-gateway-web";
      enabled = true;
      rule = [
        {
          name = "Allow gateway HTTPS and short-name redirects";
          enabled = true;
          action = "accept";
          protocol = "tcp";
          ports = [
            (toString gateway.ports.http)
            (toString gateway.ports.https)
          ];
          bidirectional = false;
          sources = [ "\${netbird_group.services.id}" ];
          destinations = [ "\${netbird_group.gateway.id}" ];
        }
      ];
    };
  };
}
