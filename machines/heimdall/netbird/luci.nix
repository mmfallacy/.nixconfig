let
  statusScript = "/usr/libexec/heimdall-netbird-status";
in
{
  flake.nuciConfigs.heimdall = {
    uci.files = [
      {
        path = "/www/luci-static/resources/view/status/include/${baseNameOf ./05_netbird.js}";
        content = builtins.readFile ./05_netbird.js;
      }
      {
        # Only expose the daemon state, not peer details or arbitrary CLI arguments.
        path = statusScript;
        executable = true;
        content = ''
          #!/bin/sh
          /usr/bin/netbird status --json | jsonfilter -e '@.daemonStatus'
        '';
      }
      {
        path = "/usr/share/rpcd/acl.d/heimdall-netbird.json";
        content = builtins.toJSON {
          heimdall-netbird = {
            description = "Read NetBird daemon status";
            read = {
              ubus.file = [ "exec" ];
              file.${statusScript} = [ "exec" ];
            };
          };
        };
      }
    ];
  };
}
