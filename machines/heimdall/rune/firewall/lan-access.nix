{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    uci.rawUci =
      let
        dhcpEntries = import ../dhcp/_services.nix;
        # Aegis and the main wired LAN share the lan firewall zone.
        allowAegisSSHToMnemon =
          let
            mnemon = lib.findFirst (entry: entry.name == "mnemon") null dhcpEntries;
          in
          if mnemon == null then
            lib.warn "Rune: mnemon is missing from dhcpEntries; skipping SSH access from Aegis" [ ]
          else
            [
              "uci set firewall.aegis_mnemon_ssh=rule"
              "uci set firewall.aegis_mnemon_ssh.name='Allow-Aegis-SSH-To-Mnemon'"
              "uci set firewall.aegis_mnemon_ssh.src='lan'"
              "uci set firewall.aegis_mnemon_ssh.dest='rune'"
              "uci set firewall.aegis_mnemon_ssh.dest_ip='${mnemon.ip}'"
              "uci set firewall.aegis_mnemon_ssh.dest_port='22'"
              "uci set firewall.aegis_mnemon_ssh.proto='tcp'"
              "uci set firewall.aegis_mnemon_ssh.family='ipv4'"
              "uci set firewall.aegis_mnemon_ssh.target='ACCEPT'"
            ];

        allowAegisHomeAssistant =
          let
            haos = lib.findFirst (entry: entry.name == "haos") null dhcpEntries;
          in
          if haos == null then
            lib.warn "Rune: haos is missing from dhcpEntries; skipping Home Assistant access from Aegis" [ ]
          else
            [
              "uci set firewall.aegis_haos=rule"
              "uci set firewall.aegis_haos.name='Allow-Aegis-Home-Assistant'"
              "uci set firewall.aegis_haos.src='lan'"
              "uci set firewall.aegis_haos.dest='rune'"
              "uci set firewall.aegis_haos.dest_ip='${haos.ip}'"
              "uci set firewall.aegis_haos.dest_port='80'"
              "uci set firewall.aegis_haos.proto='tcp'"
              "uci set firewall.aegis_haos.family='ipv4'"
              "uci set firewall.aegis_haos.target='ACCEPT'"
            ];

        allowAegisOpenhab =
          let
            openhab = lib.findFirst (
              entry: entry.name == "openhab"
            ) (throw "Rune: openhab is missing from dhcpEntries") dhcpEntries;
          in
          [
            "uci set firewall.aegis_openhab=rule"
            "uci set firewall.aegis_openhab.name='Allow-Aegis-openHAB'"
            "uci set firewall.aegis_openhab.src='lan'"
            "uci set firewall.aegis_openhab.dest='rune'"
            "uci set firewall.aegis_openhab.dest_ip='${openhab.ip}'"
            "uci set firewall.aegis_openhab.dest_port='80 8443'"
            "uci set firewall.aegis_openhab.proto='tcp'"
            "uci set firewall.aegis_openhab.family='ipv4'"
            "uci set firewall.aegis_openhab.target='ACCEPT'"
          ];
      in
      lib.flatten [
        allowAegisSSHToMnemon
        allowAegisHomeAssistant
        allowAegisOpenhab
      ];
  };
}
