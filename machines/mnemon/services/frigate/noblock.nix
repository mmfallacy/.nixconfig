{
  flake.nixosMachineModules.mnemon-frigate =
    { config, pkgs, ... }:
    {
      # NixOS activation must not also submit a synchronous container restart.
      # This does not prevent systemd from starting the service below.
      systemd.services.podman-frigate.unitConfig."X-OnlyManualStart" = true;

      systemd.services.frigate-activate = {
        description = "Start podman-frigate non blocking";
        wantedBy = [ "multi-user.target" ];
        requires = [ "container-lan-network.service" ];
        after = [ "container-lan-network.service" ];
        restartTriggers = [
          config.systemd.units."podman-frigate.service".unit
          config.systemd.units."container-lan-network.service".unit
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${pkgs.systemd}/bin/systemctl --no-block restart podman-frigate.service";
        };
      };
    };
}
