{ config, ... }:
let
  inherit (config.flake.constants.services) gateway mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config = {
    virtualisation.oci-containers = {
      backend = "podman";
      containers.openmausbot = {
        # image.nix supplies the pinned base image and Nix-packaged engines.
        environment = {
          OMB_PUBLIC_URL = "http://${mausbot.domain}:${toString gateway.ports.http}";
        };
        # A runtime path, not a Nix path literal: contents never enter the store.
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
