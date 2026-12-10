{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config = {
    virtualisation.oci-containers = {
      backend = "podman";
      containers.openmausbot = {
        environment = {
          OMB_PUBLIC_URL = "https://${mausbot.domain}";
        };
        volumes = [ "/var/lib/openmausbot:/data" ];
        extraOptions = [
          # v0.1.57 binds loopback only. Share the *guest's* network so its
          # native proxy can reach it; never publish the owner-trusting port.
          "--network=host"
          "--init"
          "--cap-drop=ALL"
          "--security-opt=no-new-privileges"
          "--memory=3g"
          "--cpus=2"
          "--pids-limit=1024"
          "--shm-size=256m"
        ];
      };
    };

    # Persist the entire container HOME, including engine credentials.
    # Numeric ownership matches the pinned image's default maus account.
    systemd.tmpfiles.rules = [
      "d /var/lib/openmausbot 0700 1001 1001 -"
    ];

    # The runtime must not start before its directories and disk are ready.
    systemd.services.podman-openmausbot = {
      requires = [ "systemd-tmpfiles-setup.service" ];
      after = [ "systemd-tmpfiles-setup.service" ];
      unitConfig.RequiresMountsFor = [
        "/var/lib/openmausbot"
        "/var/lib/containers"
      ];
    };
  };
}
