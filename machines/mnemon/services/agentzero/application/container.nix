{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config =
    { config, lib, pkgs, ... }:
    let
      podman = lib.getExe pkgs.podman;
      inherit (config.virtualisation.oci-containers.containers.agentzero) image;
    in
    {
      systemd.tmpfiles.rules = [
        # Sandbox UIDs must traverse /a0/usr to reach /shared and /workspace.
        "d /var/lib/agentzero 0711 root root -"
        "d /var/lib/agentzero-sandboxes 0700 root root -"
      ];

      virtualisation.oci-containers = {
        backend = "podman";
        containers.agentzero = {
          pull = "never";
          ports = [ "${agentzero.ip}:${toString agentzero.ports.http}:80" ];
          volumes = [
            "/var/lib/agentzero:/a0/usr"
            # v3 keeps sandbox images and installed packages outside the user workspace.
            "/var/lib/agentzero-sandboxes:/a0/sandboxes"
          ];
          environment.TZ = config.time.timeZone;
          extraOptions = [
            "--memory=3g"
            "--pids-limit=1024"
            "--shm-size=256m"
          ];
        };
      };

      systemd.services.podman-agentzero = {
        requires = [ "systemd-tmpfiles-setup.service" "nftables.service" ];
        after = [ "systemd-tmpfiles-setup.service" "nftables.service" ];
        unitConfig.RequiresMountsFor = [
          "/var/lib/agentzero"
          "/var/lib/agentzero-sandboxes"
          "/var/lib/containers"
          "/mnt/agentzero-image"
        ];
        preStart = lib.mkBefore ''
          if ! ${podman} image exists ${lib.escapeShellArg image}; then
            ${podman} load --input /mnt/agentzero-image/image.tar
          fi
        '';
      };
    };
}
