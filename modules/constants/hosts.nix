{ config, ... }:
{
  flake.constants.hosts = {
    heimdall = {
      name = "heimdall";
      ip = config.flake.constants.networks.aegis.gateway;
      domain = "heimdall.internal";
    };
    mnemon = {
      name = "mnemon";
      ip = "192.168.20.10";
      mac = "74:46:a0:a6:c4:9f";
      ports.ssh = 22;
      networking = {
        interface = "eno1";
        bridges = {
          forge = "br-forge";
          loki = "br-loki";
        };
        # Retain the existing Podman network name despite its Forge addresses.
        containerNetwork = "rune-lan";
      };
    };
  };
}
