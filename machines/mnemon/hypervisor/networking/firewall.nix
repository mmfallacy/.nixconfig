{ config, ... }:
let
  lokiBridge = config.flake.constants.hosts.mnemon.networking.bridges.loki;
in
{
  flake.nixosMachineModules.mnemon-hypervisor = {
    networking.nftables.enable = true;
    networking.nftables.tables.loki = {
      family = "inet";
      content = ''
        chain input {
          type filter hook input priority -10; policy accept;
          iifname "${lokiBridge}" drop
        }

        chain forward {
          type filter hook forward priority -10; policy accept;
          iifname "${lokiBridge}" oifname != "${lokiBridge}" drop
        }
      '';
    };
  };
}
