{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    custom.hermes.managedSettings = {
      approvals = {
        mode = "manual";

        cron_mode = "deny";
        single_query_mode = "deny";
        unattended_mode = "deny";

        destructive_slash_confirm = true;
        mcp_reload_confirm = true;
      };

      command_allowlist = [ ];
      delegation.subagent_auto_approve = false;

      security = {
        approval = {
          transport = "builtin";
          transport_fallback = "deny";
        };
        protected_instruction_files = true;
      };
    };
  };
}
