{ config, ... }:
{
  flake.constants.hosts = {
    heimdall = rec {
      name = "heimdall";
      ip = config.flake.constants.networks.aegis.gateway;
      shortDomain = "heimdall";
      domain = "${shortDomain}.${config.flake.constants.domain}";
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
        containerNetwork = "forge-lan";
      };
    };
  };
}
