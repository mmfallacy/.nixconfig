{ config, ... }:
let
  inherit (config.flake.constants.hosts) heimdall;
  inherit (config.flake.constants.networks) forge;
  inherit (config.flake.constants.services) gateway openhab frigate mausbot openclaw hermes agentzero;
  forgeBridge = config.flake.constants.hosts.mnemon.networking.bridges.forge;
in
{
  flake.nixosMachineModules.mnemon-gateway = {
    networking.firewall.interfaces.${forgeBridge}.allowedTCPPorts = [
      gateway.ports.http # Redirects only; DNS-01 does not require this port.
      gateway.ports.https
    ];

    # The listener binds Mnemon's DHCP-assigned Forge address.
    systemd.services.caddy = {
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
    };

    services.caddy = {
      enable = true;
      # Canonical names use Caddy's automatic HTTPS; backends stay on HTTP.
      virtualHosts = {
        "${heimdall.domain}".extraConfig = ''
          bind ${gateway.ip}
          reverse_proxy http://${forge.gateway}:80
        '';
        "${openhab.domain}".extraConfig = ''
          bind ${gateway.ip}
          reverse_proxy http://${openhab.ip}:${toString openhab.ports.http}
        '';
        "${frigate.domain}".extraConfig = ''
          bind ${gateway.ip}
          reverse_proxy http://${frigate.ip}:${toString frigate.ports.http}
        '';
        "${mausbot.domain}".extraConfig = ''
          bind ${gateway.ip}
          reverse_proxy http://${mausbot.ip}:${toString mausbot.ports.http}
        '';
        "${openclaw.domain}".extraConfig = ''
          bind ${gateway.ip}
          reverse_proxy http://${openclaw.ip}:${toString openclaw.ports.http}
        '';
        "${hermes.domain}".extraConfig = ''
          bind ${gateway.ip}
          reverse_proxy http://${hermes.ip}:${toString hermes.ports.http}
        '';
        "${agentzero.domain}".extraConfig = ''
          bind ${gateway.ip}
          reverse_proxy http://${agentzero.ip}:${toString agentzero.ports.http}
        '';
      };
    };
  };
}
