{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config = {
    # Guest ingress for the application, separate from the Loki NIC setup.
    networking.firewall.allowedTCPPorts = [ mausbot.ports.http ];

    # Proxy to the private owner listener; forwarded requests require pairing.
    services.caddy = {
      enable = true;
      virtualHosts.mausbot = {
        # Explicit HTTP avoids automatic HTTPS and certificate provisioning.
        hostName = "http://${mausbot.ip}:${toString mausbot.ports.http}";
        extraConfig = ''
          reverse_proxy 127.0.0.1:8799
        '';
      };
    };
  };
}
