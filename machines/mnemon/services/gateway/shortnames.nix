{ config, ... }:
let
  inherit (config.flake.constants.hosts) heimdall;
  inherit (config.flake.constants.services) gateway openhab frigate mausbot openclaw hermes agentzero;
in
{
  flake.nixosMachineModules.mnemon-gateway.services.caddy.virtualHosts = {
    # Short aliases stay HTTP-only; certificates cover the canonical names.
    "http://${heimdall.shortDomain}".extraConfig = ''
      bind ${gateway.ip}
      redir https://${heimdall.domain}{uri} 308
    '';
    "http://${openhab.shortDomain}".extraConfig = ''
      bind ${gateway.ip}
      redir https://${openhab.domain}{uri} 308
    '';
    "http://${frigate.shortDomain}".extraConfig = ''
      bind ${gateway.ip}
      redir https://${frigate.domain}{uri} 308
    '';
    "http://${mausbot.shortDomain}".extraConfig = ''
      bind ${gateway.ip}
      redir https://${mausbot.domain}{uri} 308
    '';
    "http://${openclaw.shortDomain}".extraConfig = ''
      bind ${gateway.ip}
      redir https://${openclaw.domain}{uri} 308
    '';
    "http://${hermes.shortDomain}".extraConfig = ''
      bind ${gateway.ip}
      redir https://${hermes.domain}{uri} 308
    '';
    "http://${agentzero.shortDomain}".extraConfig = ''
      bind ${gateway.ip}
      redir https://${agentzero.domain}{uri} 308
    '';
  };
}
