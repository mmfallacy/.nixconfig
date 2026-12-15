{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    custom.hermes.managedSettings.plugins = {
      enabled = [
        "google"
        "hermes-mobile-app-connector"
        "qqbot"
        "weixin"
      ];
      disabled = [ ];
    };
  };
}
