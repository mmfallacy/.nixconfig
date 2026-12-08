{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
  lokiBridge = config.flake.constants.hosts.mnemon.networking.bridges.loki;
  tapInterface = "tap-${mausbot.name}";
in
{
  flake.nixosMachineModules.mnemon-mausbot =
    { utils, ... }:
    let
      lokiBridgeDevice = "${utils.escapeSystemdPath "/sys/subsystem/net/devices/${lokiBridge}"}.device";
    in
    {
      # Wait for Loki's bridge before starting the VM.
      systemd.services."microvm@${mausbot.name}" = {
        requires = [ lokiBridgeDevice ];
        after = [ lokiBridgeDevice ];
      };

      # Attach the TAP created by microvm.nix to Loki's bridge.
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
