{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw.microvm.vms.${openclaw.name}.config.custom.openclaw.settings = {
    tools = {
      profile = "minimal";
      deny = [ "*" ];
      codeMode = false;
    };
    plugins = {
      allow = [ "openai" ];
      slots.memory = "none";
    };
    skills.allowBundled = [ ];
    browser.enabled = false;
  };
}
