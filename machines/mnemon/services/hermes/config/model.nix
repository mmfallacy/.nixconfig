{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    custom.hermes.managedSettings.model = {
      default = "gpt-6-luna";
      provider = "openai-codex";
      base_url = "https://chatgpt.com/backend-api/codex";
      api_mode = "codex_responses";
    };
  };
}
