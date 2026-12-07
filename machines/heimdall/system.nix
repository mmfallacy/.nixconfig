{ config, ... }:
{
  flake.nuciConfigs.heimdall = {
    uci.settings.system.system = [
      {
        _type = "system";
        hostname = config.flake.constants.hosts.heimdall.name;
      }
    ];
  };
}
