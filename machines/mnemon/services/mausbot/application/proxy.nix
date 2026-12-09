{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config = {
    networking.firewall.allowedTCPPorts = [ mausbot.ports.http ];

    services.caddy = {
      enable = true;
      virtualHosts.mausbot = {
        hostName = "http://${mausbot.domain}:${toString mausbot.ports.http}";
        extraConfig = ''
          reverse_proxy 127.0.0.1:8799
        '';
      };
    };
  };
}
