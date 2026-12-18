{ config, ... }:
let
  inherit (config.flake.constants.hosts) mnemon;
in
{
  flake.infrastructureConfig.netbird.resource.netbird_policy = {
    admin_mnemon = {
      name = "homelab-admin-mnemon";
      enabled = true;
      rule = [
        {
          name = "Allow admins to SSH to Mnemon";
          enabled = true;
          action = "accept";
          protocol = "tcp";
          ports = [ (toString mnemon.ports.ssh) ];
          bidirectional = false;
          sources = [ "\${netbird_group.admin.id}" ];
          destinations = [ "\${netbird_group.gateway.id}" ];
        }
      ];
    };

    admin_router = {
      name = "homelab-admin-router-ssh";
      enabled = true;
      rule = [
        {
          name = "Allow admins to SSH to the router";
          enabled = true;
          action = "accept";
          protocol = "tcp";
          ports = [ "22" ];
          bidirectional = false;
          sources = [ "\${netbird_group.admin.id}" ];
          destinations = [ "\${netbird_group.routers.id}" ];
        }
      ];
    };

    # Direct peer access keeps LuCI reachable independently of Mnemon's Caddy.
    admin_router_luci = {
      name = "homelab-admin-router-luci";
      enabled = true;
      rule = [
        {
          name = "Allow admins to access LuCI directly";
          enabled = true;
          action = "accept";
          protocol = "tcp";
          ports = [ "80" "443" ];
          bidirectional = false;
          sources = [ "\${netbird_group.admin.id}" ];
          destinations = [ "\${netbird_group.routers.id}" ];
        }
      ];
    };
  };
}
