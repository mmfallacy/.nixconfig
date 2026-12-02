{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    # Commit after all firewall modules have contributed their rules.
    uci.rawUci = lib.mkAfter [ "uci commit firewall" ];
  };
}
