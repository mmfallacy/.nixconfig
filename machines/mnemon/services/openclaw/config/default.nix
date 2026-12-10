{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw.microvm.vms.${openclaw.name}.config =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      format = pkgs.formats.json { };
      settings = format.generate "openclaw.json" config.custom.openclaw.settings;
    in
    {
      options.custom.openclaw.settings = lib.mkOption {
        type = format.type;
        default = { };
        description = "Openclaw JSON Configuration";
      };

      config.virtualisation.oci-containers.containers.openclaw = {
        environment = {
          OPENCLAW_CONFIG_PATH = "/etc/openclaw/openclaw.json";
          OPENCLAW_CONFIG_READONLY = "1";
        };
        volumes = [ "${settings}:/etc/openclaw/openclaw.json:ro" ];
      };
    };
}
