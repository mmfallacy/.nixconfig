{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config =
    { config, lib, pkgs, ... }:
    let
      json = pkgs.formats.json { };

      plugin = lib.types.submodule {
        options = {
          enable = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
            description = "Bundled plugin default. Leave unset to inherit the image's toggle.";
          };
          settings = lib.mkOption {
            type = lib.types.nullOr (lib.types.attrsOf json.type);
            default = null;
            description = "Complete non-secret global config.json. Scoped overrides remain writable.";
          };
        };
      };

      pluginVolumes = name: cfg:
        let
          marker = builtins.toFile "agentzero-plugin-toggle" "";
          toggle = if cfg.enable then "1" else "0";
          settings = json.generate "agentzero-${name}.json" cfg.settings;
        in
        # Keep toggle markers out of persistent storage so removing the option restores defaults.
        lib.optional (cfg.enable != null) "${marker}:/a0/plugins/${name}/.toggle-${toggle}:ro"
        ++ lib.optional (cfg.settings != null) "${settings}:/a0/usr/plugins/${name}/config.json:ro";
    in
    {
      options.custom.agentzero.managedPlugins = lib.mkOption {
        type = lib.types.attrsOf plugin;
        default = { };
        description = "Agent Zero plugin defaults and settings keyed by plugin directory name.";
      };

      config.virtualisation.oci-containers.containers.agentzero.volumes = lib.mkAfter (
        lib.concatLists (lib.mapAttrsToList pluginVolumes config.custom.agentzero.managedPlugins)
      );
    };
}
