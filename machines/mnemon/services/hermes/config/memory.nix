{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    custom.hermes.managedSettings.memory = {
      memory_enabled = true;
      user_profile_enabled = true;
      provider = "";
      memory_char_limit = 2200;
      nudge_interval = 10;
      write_approval = true;
    };
  };
}
