{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw.microvm.vms.${openclaw.name}.config.custom.openclaw.settings = {
    cron.enabled = false;
    discovery.mdns.mode = "off";
    update = {
      checkOnStart = false;
      auto.enabled = false;
    };
  };
}
