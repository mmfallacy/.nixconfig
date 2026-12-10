{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw.microvm.vms.${openclaw.name}.config = {
    systemd.tmpfiles.rules = [
      "d /var/lib/openclaw-secrets 0700 root root -"
    ];

    systemd.services.openclaw-auth = {
      description = "Provision OpenClaw gateway token";
      requires = [ "systemd-tmpfiles-setup.service" ];
      after = [ "systemd-tmpfiles-setup.service" ];
      unitConfig.RequiresMountsFor = [ "/var/lib/openclaw-secrets" ];
      serviceConfig = {
        Type = "oneshot";
        UMask = "0077";
      };
      script = ''
        if [ ! -s /var/lib/openclaw-secrets/gateway.env ]; then
          {
            printf 'OPENCLAW_GATEWAY_TOKEN='
            od -An -N32 -tx1 /dev/urandom | tr -d ' \n'
            printf '\n'
          } > /var/lib/openclaw-secrets/gateway.env
        fi
      '';
    };
  };
}
