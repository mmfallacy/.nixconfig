{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
  encrypted = ./agentzero.env.age;
in
{
  flake.nixosMachineModules.mnemon-agentzero =
    { pkgs, ... }:
    if !builtins.pathExists encrypted then
      {
        warnings = [ "Agent Zero will stay stopped until auth/agentzero.env.age is added to Git." ];
      }
    else
      {
        systemd.services.agentzero-auth = {
          description = "Decrypt Agent Zero credentials on Mnemon";
          partOf = [ "microvm@${agentzero.name}.service" ];
          unitConfig.RequiresMountsFor = [ "/home/mmfallacy/.ssh" ];
          path = [ pkgs.age pkgs.coreutils ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            RuntimeDirectory = "agentzero-auth";
            RuntimeDirectoryMode = "0700";
            UMask = "0077";
          };
          script = ''
            set -eu
            temporary=$(mktemp /run/agentzero-auth/.env.XXXXXX)
            trap 'rm -f -- "$temporary"' EXIT
            age --decrypt --identity /home/mmfallacy/.ssh/id_ed25519 \
              --output "$temporary" ${encrypted}
            mv -f -- "$temporary" /run/agentzero-auth/agentzero.env
          '';
        };

        systemd.services."microvm-virtiofsd@${agentzero.name}" = {
          requires = [ "agentzero-auth.service" ];
          after = [ "agentzero-auth.service" ];
        };
        systemd.services."microvm@${agentzero.name}" = {
          requires = [ "agentzero-auth.service" ];
          after = [ "agentzero-auth.service" ];
          restartTriggers = [ encrypted ];
        };

        microvm.vms.${agentzero.name}.config.microvm.shares = [
          {
            proto = "virtiofs";
            tag = "agentzero-auth";
            source = "/run/agentzero-auth";
            mountPoint = "/run/agentzero-auth";
            readOnly = true;
          }
        ];
      };
}
