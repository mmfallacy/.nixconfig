{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    uci.rawUci =
      let
        dhcpEntries = import ./dhcp/_services.nix;
        haos = lib.findFirst (entry: entry.name == "haos") null dhcpEntries;
        openhab = lib.findFirst (entry: entry.name == "openhab") null dhcpEntries;
        frigate = lib.findFirst (entry: entry.name == "frigate") null dhcpEntries;
      in
      (
        if haos == null then
          lib.warn "Forge: haos is missing from dhcpEntries; skipping mnemon-haos.internal DNS" [ ]
        else
          [
            "uci set dhcp.mnemon_haos_internal=domain"
            "uci set dhcp.mnemon_haos_internal.name='mnemon-haos.internal'"
            "uci set dhcp.mnemon_haos_internal.ip='${haos.ip}'"
            "uci commit dhcp"
          ]
      )
      ++ (
        if openhab == null then
          lib.warn "Forge: openhab is missing from dhcpEntries; skipping mnemon-openhab.internal DNS" [ ]
        else
          [
            "uci set dhcp.mnemon_openhab_internal=domain"
            "uci set dhcp.mnemon_openhab_internal.name='mnemon-openhab.internal'"
            "uci set dhcp.mnemon_openhab_internal.ip='${openhab.ip}'"
            "uci commit dhcp"
          ]
      )
      ++ (
        if frigate == null then
          lib.warn "Forge: frigate is missing from dhcpEntries; skipping mnemon-frigate.internal DNS" [ ]
        else
          [
            "uci set dhcp.mnemon_frigate_internal=domain"
            "uci set dhcp.mnemon_frigate_internal.name='mnemon-frigate.internal'"
            "uci set dhcp.mnemon_frigate_internal.ip='${frigate.ip}'"
            "uci commit dhcp"
          ]
      );
  };
}
