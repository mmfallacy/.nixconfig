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
          execution_exec := "podman exec --user hermes --env HOME=/opt/data hermes docker"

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

          # Raw UI/user YAML for review; check for inline secrets before committing.
          config-user:
              @cat /var/lib/hermes/config.yaml

          # Show the Nix-owned layer separately from UI experiments.
          config-managed:
              @podman exec hermes cat /etc/hermes-managed/config.yaml

          # Probe the socket as the application user, not as container root.
          execution-check:
              systemctl --no-pager status hermes-execution
              {{execution_exec}} info
              {{execution_exec}} run --rm --network=none --memory=128m --cpus=1 --pids-limit=64 --cap-drop=ALL --security-opt=no-new-privileges localhost/hermes-sandbox:deployed /bin/sh -ec 'id; python3 --version; test ! -S /var/run/docker.sock; test ! -e /opt/data/auth.json'

          execution-ps:
              {{execution_exec}} ps -a --filter label=hermes-agent=1

          # Remove only stopped Hermes execution containers.
          execution-prune:
              {{execution_exec}} container prune --force --filter label=hermes-agent=1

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
