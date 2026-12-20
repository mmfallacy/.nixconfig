{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
  lokiBridge = config.flake.constants.hosts.mnemon.networking.bridges.loki;
  tapInterface = "tap-${agentzero.name}";
in
{
  flake.nixosMachineModules.mnemon-agentzero =
    { utils, ... }:
    let
      lokiBridgeDevice = "${utils.escapeSystemdPath "/sys/subsystem/net/devices/${lokiBridge}"}.device";
    in
    {
      systemd.services."microvm@${agentzero.name}" = {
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
