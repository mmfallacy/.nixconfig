{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
  plugin = "/a0/plugins/appearance-overhaul";
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config = {
    virtualisation.oci-containers.containers.agentzero.volumes = [
      "${./plugin.yaml}:${plugin}/plugin.yaml:ro"
      "${./default_config.yaml}:${plugin}/default_config.yaml:ro"
      "${./extensions}:${plugin}/extensions:ro"
    ];
  };
}
