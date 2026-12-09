{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config = {
    # Persist the entire container HOME, including engine credentials.
    # Numeric ownership matches the pinned image's default maus account.
    systemd.tmpfiles.rules = [
      "d /var/lib/openmausbot 0700 1001 1001 -"
      "d /var/lib/private 0700 root root -"
      "f /var/lib/private/openmausbot.env 0600 root root -"
    ];

    # The runtime must not start before its directories and disk are ready.
    systemd.services.podman-openmausbot = {
      requires = [ "systemd-tmpfiles-setup.service" ];
      after = [ "systemd-tmpfiles-setup.service" ];
      unitConfig.RequiresMountsFor = [
        "/var/lib/openmausbot"
        "/var/lib/private"
        "/var/lib/containers"
      ];
    };
  };
}
