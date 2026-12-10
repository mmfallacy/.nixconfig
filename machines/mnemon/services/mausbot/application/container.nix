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
        environmentFiles = [ "/var/lib/private/openmausbot.env" ];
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
  };
}
