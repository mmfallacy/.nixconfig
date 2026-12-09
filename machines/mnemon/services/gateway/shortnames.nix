{ config, ... }:
let
  inherit (config.flake.constants.hosts) heimdall;
  inherit (config.flake.constants.services) gateway openhab frigate mausbot;
in
{
  flake.nixosMachineModules.mnemon-gateway.services.caddy.virtualHosts = {
    # Use temporary redirects until the canonical targets switch to HTTPS.
    "http://${heimdall.shortDomain}:${toString gateway.ports.http}".extraConfig = ''
      bind ${gateway.ip}
      redir http://${heimdall.domain}:${toString gateway.ports.http}{uri} 307
    '';
    "http://${openhab.shortDomain}:${toString gateway.ports.http}".extraConfig = ''
      bind ${gateway.ip}
      redir http://${openhab.domain}:${toString gateway.ports.http}{uri} 307
    '';
    "http://${frigate.shortDomain}:${toString gateway.ports.http}".extraConfig = ''
      bind ${gateway.ip}
      redir http://${frigate.domain}:${toString gateway.ports.http}{uri} 307
    '';
    "http://${mausbot.shortDomain}:${toString gateway.ports.http}".extraConfig = ''
      bind ${gateway.ip}
      redir http://${mausbot.domain}:${toString gateway.ports.http}{uri} 307
    '';
  };
}
