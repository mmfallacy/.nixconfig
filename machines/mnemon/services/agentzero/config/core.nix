{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config =
    { config, ... }:
    {
      custom.agentzero.managedSettings = {
        update_check_enabled = false;
        workdir_show = false;
        timezone = config.time.timeZone;
        time_format = "24h";

        ui_control_visibility =
          let
            hidden = { desktop = false; mobile = false; };
          in
          {
            time = hidden;
            contextWindowUsage = hidden;
            rightCanvasRail = hidden;
          };
      };
    };
}
