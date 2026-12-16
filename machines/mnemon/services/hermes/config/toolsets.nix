{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    custom.hermes.managedSettings = {
      # The Webapp uses the CLI toolset policy; skill/memory writes are gated.
      platform_toolsets.cli = [
        "terminal"
        "file"
        "code_execution"
        "web"
        "vision"
        "memory"
        "session_search"
        "skills"
        "todo"
      ];
      # Also subtract tools added by GUI capabilities or per-session selections.
      agent.disabled_toolsets = [
        "browser"
        "computer_use"
        "connections"
        "delegation"
        "cronjob"
        "desktop_ui"
        "project"
        "kanban"
      ];
    };
  };
}
