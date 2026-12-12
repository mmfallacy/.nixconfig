{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.just ];
      environment.etc."hermes/justfile".text = # bash
        ''
          set positional-arguments

          container_exec := "podman exec -it hermes"

          default:
              @just --list

          # Stop the supervised gateway, not the container, while configuring.
          # If setup fails/cancels, use `just restart` when ready.
          setup:
              podman exec hermes hermes gateway stop
              {{container_exec}} hermes setup
              systemctl restart podman-hermes

          # Container status alone does not prove that the supervised gateway is up.
          status:
              systemctl --no-pager status podman-hermes
              podman exec hermes hermes gateway status

          doctor:
              {{container_exec}} hermes doctor

          # Show service output and the persistent gateway log, when present.
          logs:
              journalctl -u podman-hermes -b -n 100 --no-pager
              if [ -f /var/lib/hermes/logs/gateways/default/current ]; then tail -n 100 /var/lib/hermes/logs/gateways/default/current; fi

          logs-follow:
              podman logs --tail 100 -f hermes

          # Run another Hermes CLI command; its image shim drops root privileges.
          hermes +args:
              {{container_exec}} hermes "$@"

          shell:
              podman exec -it --user hermes --env HOME=/opt/data hermes /bin/bash

          version:
              podman exec hermes hermes --version

          restart:
              systemctl restart podman-hermes

          disk:
              findmnt /var
              df -h /var
        '';

      systemd.tmpfiles.rules = [
        "L /root/justfile - - - - /etc/hermes/justfile"
      ];
    };
}
