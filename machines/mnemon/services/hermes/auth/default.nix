{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes =
    { pkgs, ... }:
    let
      encryptedCredentials = ./webapp.env.age;
      credentialsFile = "/run/hermes-webapp/webapp.env";
    in
    {
      systemd.services.hermes-webapp-auth = {
        description = "Decrypt Hermes Webapp credentials on Mnemon";
        partOf = [ "microvm@${hermes.name}.service" ];
        unitConfig.RequiresMountsFor = [ "/home/mmfallacy/.ssh" ];
        path = [
          pkgs.age
          pkgs.coreutils
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          RuntimeDirectory = "hermes-webapp";
          RuntimeDirectoryMode = "0700";
          UMask = "0077";
        };
        # Decrypt only at runtime; never put the hash or signing key in the store.
        script = ''
          set -eu
          temporary=$(mktemp /run/hermes-webapp/.webapp.env.XXXXXX)
          trap 'rm -f -- "$temporary"' EXIT

          age --decrypt \
            --identity /home/mmfallacy/.ssh/id_ed25519 \
            --output "$temporary" \
            ${encryptedCredentials}

          mv -f -- "$temporary" ${credentialsFile}
        '';
      };

      systemd.services."microvm-virtiofsd@${hermes.name}" = {
        requires = [ "hermes-webapp-auth.service" ];
        after = [ "hermes-webapp-auth.service" ];
      };

      systemd.services."microvm@${hermes.name}" = {
        requires = [ "hermes-webapp-auth.service" ];
        after = [ "hermes-webapp-auth.service" ];
        restartTriggers = [ encryptedCredentials ];
      };

      microvm.vms.${hermes.name}.config = {
        microvm.shares = [
          {
            proto = "virtiofs";
            tag = "hermes-webapp-auth";
            source = "/run/hermes-webapp";
            mountPoint = "/run/hermes-webapp";
            readOnly = true;
          }
        ];

        virtualisation.oci-containers.containers.hermes = {
          environment.HERMES_DASHBOARD_BASIC_AUTH_USERNAME = "mmfallacy";
          environmentFiles = [ credentialsFile ];
        };

        systemd.services.podman-hermes.unitConfig.RequiresMountsFor = [
          "/run/hermes-webapp"
        ];
      };
    };
}
