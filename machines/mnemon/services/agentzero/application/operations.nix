{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.just ];
      environment.etc."agentzero/justfile".text = # bash
        ''
          set positional-arguments

          run := "podman exec -w /a0 agentzero"
          sandbox := run + " python -m helpers.sandbox"

          default:
              @just --list

          # Run all three diagnostics for the default sandbox or a named sandbox.
          sandbox-check name="default": doctor (sandbox-inspect name) sandbox-permissions

          # Check the PRoot runtime and image cache.
          doctor:
              {{run}} python -c 'from helpers import dotenv, sandbox; dotenv.load_dotenv(); print(*sandbox.get_manager().doctor(), sep="\n")'

          # List sandbox names and states.
          sandbox-list:
              {{sandbox}} list

          # Show the sandbox state and last startup error.
          sandbox-inspect name="default":
              {{sandbox}} inspect "$1"

          # Show numeric ownership and traversal permissions without printing credentials.
          sandbox-permissions:
              {{run}} ls -ldn /a0 /a0/usr /a0/usr/sandbox-shared /a0/usr/sandbox_data /a0/sandboxes

          status:
              systemctl --no-pager status podman-agentzero

          health:
              podman healthcheck run agentzero

          logs:
              journalctl -u podman-agentzero -b -n 100 --no-pager

          logs-follow:
              podman logs --tail 100 -f agentzero

          shell:
              podman exec -it -w /a0 agentzero /bin/bash

          restart:
              systemctl restart podman-agentzero

          disk:
              df -h /var
              podman system df
        '';

      systemd.tmpfiles.rules = [
        "L /root/justfile - - - - /etc/agentzero/justfile"
      ];
    };
}
