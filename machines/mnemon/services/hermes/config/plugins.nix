{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    custom.hermes.managedSettings.plugins = {
      enabled = [
        "google"
      ];
      disabled = [
        "hermes-mobile-app-connector"
        "qqbot"
        "weixin"
      ];
    };
  };
}
