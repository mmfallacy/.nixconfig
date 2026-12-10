{ config, ... }:
let
  inherit (config.flake.constants.services) gateway openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw.microvm.vms.${openclaw.name}.config.custom.openclaw.settings.gateway =
    {
      mode = "local";
      bind = "lan";
      port = openclaw.ports.http;
      publicOrigin = "https://${openclaw.domain}";
      trustedProxies = [
        gateway.ip
      ];
      auth = {
        mode = "token";
        token = "\${OPENCLAW_GATEWAY_TOKEN}";
        allowTailscale = false;
      };
      controlUi = {
        enabled = true;
        allowedOrigins = [
          "https://${openclaw.domain}"
        ];
      };
      terminal.enabled = false;
      tailscale.mode = "off";
    };
}
