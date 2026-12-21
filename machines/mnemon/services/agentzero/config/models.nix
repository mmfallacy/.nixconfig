{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config = {
    custom.agentzero.modelPreset = "Default";
    custom.agentzero.modelPresets = [
      {
        name = "Default";
        chat = {
          provider = "codex_oauth";
          name = "gpt-6-luna";
          api_base = "";
          ctx_length = 200000;
          ctx_history = 0.7;
          vision = true;
          max_embeds = 10;
          rl_requests = 0;
          rl_input = 0;
          rl_output = 0;
        };
        utility = {
          provider = "codex_oauth";
          name = "gpt-5.6-luna";
          api_base = "";
          ctx_length = 128000;
          ctx_input = 0.7;
          rl_requests = 0;
          rl_input = 0;
          rl_output = 0;
        };
        embedding = {
          provider = "huggingface";
          name = "sentence-transformers/all-MiniLM-L6-v2";
          api_base = "";
          rl_requests = 0;
          rl_input = 0;
        };
      }
    ];
  };
}
