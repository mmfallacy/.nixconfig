{ config, ... }:
let
  inherit (config.flake.constants) hosts;
  clients = [
    "\${netbird_group.services.id}"
    "\${netbird_group.admin.id}"
  ];
in
{
  flake.infrastructureConfig.netbird = {
    data.netbird_peer.heimdall.name = hosts.heimdall.name;

    resource.netbird_nameserver_group.homelab = {
      name = "homelab-dns";
      enabled = true;
      primary = true;
      search_domains_enabled = false;
      domains = [ ];
      groups = clients;
      nameservers = [
        {
          ip = "\${data.netbird_peer.heimdall.ip}";
          ns_type = "udp";
          port = 53;
        }
      ];
    };

    resource.netbird_policy.dns = {
      for_each = {
        udp = "udp";
        tcp = "tcp";
      };
      name = "homelab-dns-\${each.key}";
      enabled = true;
      rule = [
        {
          name = "Allow DNS over \${each.key}";
          protocol = "\${each.value}";
          enabled = true;
          action = "accept";
          bidirectional = false;
          ports = [ "53" ];
          sources = clients;
          destinations = [ "\${netbird_group.routers.id}" ];
        }
      ];
    };
  };
}
