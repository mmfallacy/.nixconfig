{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config = {
    custom.agentzero.managedPlugins._a0_connector.enable = false;
  };
}
