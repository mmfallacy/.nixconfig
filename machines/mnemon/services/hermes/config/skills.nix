{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    custom.hermes.managedSettings.skills = {
      write_approval = true;
      guard_agent_created = true;
      inline_shell = false;
      project_discovery = false;
      trusted_project_dirs = [ ];
      external_dirs = [ ];
    };
  };
}
