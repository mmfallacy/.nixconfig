{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw.microvm.vms.${openclaw.name}.config.custom.openclaw.settings.agents.defaults = {
    workspace = "/home/node/workspace";
    model.primary = "openai/gpt-6-astra";
    # Use Codex OAuth with the embedded loop, not a second CLI harness.
    models."openai/gpt-6-astra".agentRuntime.id = "openclaw";
    promptCacheKeepWarm = false;
  };
}
