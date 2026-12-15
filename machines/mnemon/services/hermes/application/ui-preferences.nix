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
      preferences = (pkgs.formats.json { }).generate "hermes-ui-preferences.json" {
        version = 1;
        revision = 1;
        values = config.custom.hermes.uiPreferences;
      };
    in
    {
      options.custom.hermes.uiPreferences = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Initial Webapp UI preferences";
      };

      config.systemd.services.podman-hermes = {
        path = [ pkgs.jq ];
        preStart = lib.mkBefore ''
          preferences=/var/lib/hermes/ui-preferences.json
          if [ ! -e "$preferences" ] && [ ! -L "$preferences" ]; then
            temporary=$(mktemp /var/lib/hermes/.ui-preferences.json.XXXXXX)
            trap 'rm -f -- "$temporary"' EXIT

            generation=$(cat /proc/sys/kernel/random/uuid)
            jq --arg generation "$generation" \
              '. + {generation: $generation}' ${preferences} > "$temporary"

            chown 10000:10000 "$temporary"
            mv --no-clobber --no-target-directory -- "$temporary" "$preferences"
          fi
        '';
      };
    };
}
