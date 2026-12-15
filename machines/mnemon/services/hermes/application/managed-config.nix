{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      format = pkgs.formats.yaml { };
      settings = format.generate "hermes-managed.yaml" config.custom.hermes.managedSettings;
    in
    {
      options.custom.hermes.managedSettings = lib.mkOption {
        type = format.type;
        default = { };
        description = "Non-secret Hermes settings pinned by Nix over the writable user configuration.";
      };

      config.virtualisation.oci-containers.containers.hermes = {
        environment.HERMES_MANAGED_DIR = "/etc/hermes-managed";
        volumes = [ "${settings}:/etc/hermes-managed/config.yaml:ro" ];
      };
    };
}
