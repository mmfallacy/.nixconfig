{ config, ... }:
let
  inherit (config.flake.constants.hosts) heimdall;
  inherit (config.flake.constants.networks) forge;
  inherit (config.flake.constants.services) gateway openhab frigate mausbot;
  forgeBridge = config.flake.constants.hosts.mnemon.networking.bridges.forge;
in
{
  flake.nixosMachineModules.mnemon-gateway = {
    networking.firewall.interfaces.${forgeBridge}.allowedTCPPorts = [ gateway.ports.http ];

    # The listener binds Mnemon's DHCP-assigned Forge address.
    systemd.services.caddy = {
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
    };

    services.caddy = {
      enable = true;
      # HTTP-only migration stage: no certificates or HTTPS redirects yet.
      globalConfig = ''
        auto_https off
      '';
      virtualHosts = {
        "http://${heimdall.domain}:${toString gateway.ports.http}".extraConfig = ''
          bind ${gateway.ip}
          reverse_proxy http://${forge.gateway}:80
        '';
        "http://${openhab.domain}:${toString gateway.ports.http}".extraConfig = ''
          bind ${gateway.ip}
          reverse_proxy http://${openhab.ip}:${toString openhab.ports.http}
        '';
        "http://${frigate.domain}:${toString gateway.ports.http}".extraConfig = ''
          bind ${gateway.ip}
          reverse_proxy http://${frigate.ip}:${toString frigate.ports.http}
        '';
        "http://${mausbot.domain}:${toString gateway.ports.http}".extraConfig = ''
          bind ${gateway.ip}
          reverse_proxy http://${mausbot.ip}:${toString mausbot.ports.http}
        '';
      };
    };
  };
}
