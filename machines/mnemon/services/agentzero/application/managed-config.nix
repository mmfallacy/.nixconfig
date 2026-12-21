{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config =
    { config, lib, pkgs, ... }:
    let
      cfg = config.custom.agentzero;
      json = pkgs.formats.json { };
      yaml = pkgs.formats.yaml { };
      settings = json.generate "agentzero-settings.json" cfg.managedSettings;
      presets = yaml.generate "agentzero-presets.yaml" cfg.modelPresets;
      selection = json.generate "agentzero-model.json" { model_preset = cfg.modelPreset; };
    in
    {
      options.custom.agentzero = {
        managedSettings = lib.mkOption {
          type = lib.types.attrsOf json.type;
          default = { };
          description = "Non-secret global settings. Agent Zero supplies omitted defaults.";
        };
        modelPresets = lib.mkOption {
          type = lib.types.listOf (lib.types.attrsOf yaml.type);
          description = "Global model presets. Keep API keys in the age-managed environment.";
        };
        modelPreset = lib.mkOption {
          type = lib.types.str;
          default = "Default";
          description = "Global preset selected unless a project, agent or chat overrides it.";
        };
      };

      # Only global files are managed. Scoped settings and OAuth stay writable under /a0/usr.
      config.virtualisation.oci-containers.containers.agentzero.volumes = lib.mkAfter [
        "${settings}:/a0/usr/settings.json:ro"
        "${presets}:/a0/usr/plugins/_model_config/presets.yaml:ro"
        "${selection}:/a0/usr/plugins/_model_config/config.json:ro"
      ];
    };
}
