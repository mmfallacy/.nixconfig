{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
  lokiBridge = config.flake.constants.hosts.mnemon.networking.bridges.loki;
  tapInterface = "tap-${hermes.name}";
in
{
  flake.nixosMachineModules.mnemon-hermes =
    { utils, ... }:
    let
      lokiBridgeDevice = "${utils.escapeSystemdPath "/sys/subsystem/net/devices/${lokiBridge}"}.device";
    in
    {
      systemd.services."microvm@${hermes.name}" = {
        requires = [ lokiBridgeDevice ];
        after = [ lokiBridgeDevice ];
      };

      systemd.network.networks."40-${tapInterface}" = {
        matchConfig.Name = tapInterface;
        networkConfig = {
          Bridge = lokiBridge;
          DHCP = "no";
          LinkLocalAddressing = "no";
          IPv6AcceptRA = false;
        };
        linkConfig.RequiredForOnline = "no";
      };
    };
}
