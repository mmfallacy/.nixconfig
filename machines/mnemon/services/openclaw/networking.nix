{ config, ... }:
let
  inherit (config.flake.constants.services) gateway openclaw;
  lokiBridge = config.flake.constants.hosts.mnemon.networking.bridges.loki;
  tapInterface = "tap-${openclaw.name}";
in
{
  flake.nixosMachineModules.mnemon-openclaw =
    { utils, ... }:
    let
      lokiBridgeDevice = "${utils.escapeSystemdPath "/sys/subsystem/net/devices/${lokiBridge}"}.device";
    in
    {
      systemd.services."microvm@${openclaw.name}" = {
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

      microvm.vms.${openclaw.name}.config = {
        # Only Mnemon's gateway may reach OpenClaw on the guest network.
        networking.firewall.extraInputRules = ''
          ip saddr ${gateway.ip}/32 tcp dport ${toString openclaw.ports.http} accept
        '';

        microvm.interfaces = [
          {
            type = "tap";
            id = tapInterface;
            mac = openclaw.mac;
          }
        ];

        networking.useDHCP = false;
        networking.enableIPv6 = false;

        systemd.network.enable = true;
        systemd.network.networks."10-loki" = {
          matchConfig.MACAddress = openclaw.mac;
          networkConfig = {
            DHCP = "ipv4";
            LinkLocalAddressing = "no";
            IPv6AcceptRA = false;
          };
          dhcpV4Config.ClientIdentifier = "mac";
        };
      };
    };
}
