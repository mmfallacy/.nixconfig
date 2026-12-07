{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    # Commit after Forge's access and router-management rules.
    uci.rawUci = lib.mkOrder 1200 [ "uci commit firewall" ];
  };
}
