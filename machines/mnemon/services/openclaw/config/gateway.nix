{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw.microvm.vms.${openclaw.name}.config.custom.openclaw.settings.gateway =
    {
      mode = "local";
      bind = "loopback";
      port = 18789;
      auth = {
        mode = "token";
        token = "\${OPENCLAW_GATEWAY_TOKEN}";
        allowTailscale = false;
      };
      controlUi = {
        enabled = true;
        allowedOrigins = [
          "http://127.0.0.1:18789"
          "http://localhost:18789"
        ];
      };
      terminal.enabled = false;
      tailscale.mode = "off";
    };
}
