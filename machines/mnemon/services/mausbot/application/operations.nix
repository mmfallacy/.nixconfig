{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.just ];
      environment.etc."mausbot/justfile".text = # bash
        ''
          set positional-arguments

          container_exec := "podman exec -it openmausbot"

          # List available commands.
          default:
              @just --list

          # Sign in to Claude Code; open the printed URL on your own computer.
          login-claude:
              {{container_exec}} claude auth login

          # Sign in to Codex using its headless device-code flow.
          login-codex:
              {{container_exec}} codex login --device-auth

          # Connect an OpenCode provider interactively.
          login-opencode:
              {{container_exec}} opencode auth login

          # Generate an owner/admin pairing link. Treat the output as a credential.
          pair:
              {{container_exec}} openmausbot pair

          # Generate a restricted client pairing link.
          pair-client:
              {{container_exec}} openmausbot pair --client

          # Inspect application and proxy service status.
          status:
              systemctl --no-pager status podman-openmausbot caddy

          # Run the image's health check and show container status.
          health:
              podman healthcheck run openmausbot
              podman ps --filter name=openmausbot

          # Show the latest 100 application and proxy log entries from this boot.
          logs:
              journalctl -u podman-openmausbot -u caddy -b -n 100 --no-pager

          # Stream application and proxy logs until Ctrl+C.
          logs-follow:
              journalctl -u podman-openmausbot -u caddy -b -n 100 -f

          # Print the installed engine versions.
          versions:
              podman exec openmausbot claude --version
              podman exec openmausbot codex --version
              podman exec openmausbot opencode --version

          # Open a container shell as the application's default user, not root.
          shell:
              {{container_exec}} /bin/sh

          # Run another OpenMausBot CLI command, for example: just omb sessions.
          omb +args:
              {{container_exec}} openmausbot "$@"

          # Restart the application; interrupts in-flight work.
          restart:
              systemctl restart podman-openmausbot

          # Restart only Caddy.
          restart-proxy:
              systemctl restart caddy

          # Check the persistent mount and remaining disk space.
          disk:
              findmnt /var
              df -h /var
        '';

      # Root's SSH session starts in /root. Keep a stable link across rebuilds
      # without overwriting an existing user-managed justfile.
      systemd.tmpfiles.rules = [
        "L /root/justfile - - - - /etc/mausbot/justfile"
      ];
    };
}
