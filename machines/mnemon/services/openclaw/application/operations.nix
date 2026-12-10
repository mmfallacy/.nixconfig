{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw.microvm.vms.${openclaw.name}.config =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.just ];
      environment.etc."openclaw/justfile".text = # bash
        ''
          set positional-arguments

          container_exec := "podman exec -it openclaw"
          cli := "node openclaw.mjs"

          # List available commands.
          default:
              @just --list

          # Print the gateway token; treat the output as a secret.
          token:
              @sed -n 's/^OPENCLAW_GATEWAY_TOKEN=//p' /var/lib/openclaw-secrets/gateway.env

          # Sign in using Codex OAuth, not a separately installed Codex CLI.
          login-codex:
              {{container_exec}} {{cli}} models auth login --provider openai

          # Validate the Nix-owned application config.
          validate:
              podman exec openclaw {{cli}} config validate

          # Inspect the application service and configured model/auth status.
          status:
              systemctl --no-pager status podman-openclaw
              podman exec openclaw {{cli}} models status

          # Run the image's health check and show container status.
          health:
              podman healthcheck run openclaw
              podman ps --filter name=openclaw

          # Show the latest 100 application log entries from this boot.
          logs:
              journalctl -u podman-openclaw -b -n 100 --no-pager

          # Print the installed OpenClaw version.
          version:
              podman exec openclaw {{cli}} --version

          # Run another OpenClaw CLI command.
          openclaw +args:
              {{container_exec}} {{cli}} "$@"

          # Restart the application; interrupts in-flight work.
          restart:
              systemctl restart podman-openclaw

          # Check the persistent mount and remaining disk space.
          disk:
              findmnt /var
              df -h /var
        '';

      systemd.tmpfiles.rules = [
        "L /root/justfile - - - - /etc/openclaw/justfile"
      ];
    };
}
