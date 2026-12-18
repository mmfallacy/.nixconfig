{ config, ... }:
let
  inherit (config.flake.constants.services) frigate;
in
{
  flake.infrastructureConfig.netbird.resource = {
    netbird_network_resource.frigate = {
      network_id = "\${netbird_network.homelab.id}";
      name = "homelab-frigate";
      address = "${frigate.ip}/32";
      groups = [ "\${netbird_group.frigate.id}" ];
      enabled = true;
    };

    netbird_policy.frigate_webrtc = {
      for_each = {
        udp = "udp";
        tcp = "tcp";
      };
      name = "homelab-frigate-webrtc-\${each.key}";
      enabled = true;
      rule = [
        {
          name = "Allow Frigate WebRTC over \${each.key}";
          protocol = "\${each.value}";
          enabled = true;
          action = "accept";
          bidirectional = false;
          ports = [ (toString frigate.ports.webrtc) ];
          sources = [ "\${netbird_group.services.id}" ];
          destinations = [ "\${netbird_group.frigate.id}" ];
        }
      ];
    };
  };
}
