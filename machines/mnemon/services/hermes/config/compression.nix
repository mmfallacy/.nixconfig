{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    custom.hermes.managedSettings.compression = {
      enabled = true;
      threshold = 0.50;
      target_ratio = 0.20;
      protect_first_n = 3;
      protect_last_n = 20;
      max_attempts = 3;
      abort_on_summary_failure = true;
    };
  };
}
