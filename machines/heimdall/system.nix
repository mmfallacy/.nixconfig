{ config, ... }:
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      "uci set attendedsysupgrade.client.login_check_for_upgrades='1'"
      "uci commit attendedsysupgrade"
    ];

    uci.settings.system.system = [
      {
        _type = "system";
        hostname = config.flake.constants.hosts.heimdall.name;
      }
    ];
  };
}
