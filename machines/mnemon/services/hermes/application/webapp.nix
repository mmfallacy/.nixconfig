{ config, ... }:
let
  inherit (config.flake.constants.services) gateway hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    custom.hermes.managedSettings = {
      webapp = {
        enabled = true;
        host = "0.0.0.0";
        port = hermes.ports.http;
        public_url = "https://${hermes.domain}";
      };
      # TLS terminates on Mnemon; trust forwarded headers only from its gateway.
      dashboard.trusted_proxies = [ gateway.ip ];
    };
  };
}
