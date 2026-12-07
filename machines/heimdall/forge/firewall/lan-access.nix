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
            lib.warn "Forge: mnemon is missing from dhcpEntries; skipping SSH access from Aegis" [ ]
          else
            [
              "uci set firewall.aegis_mnemon_ssh=rule"
              "uci set firewall.aegis_mnemon_ssh.name='Allow-Aegis-SSH-To-Mnemon'"
              "uci set firewall.aegis_mnemon_ssh.src='lan'"
              "uci set firewall.aegis_mnemon_ssh.dest='forge'"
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
            lib.warn "Forge: haos is missing from dhcpEntries; skipping Home Assistant access from Aegis" [ ]
          else
            [
              "uci set firewall.aegis_haos=rule"
              "uci set firewall.aegis_haos.name='Allow-Aegis-Home-Assistant'"
              "uci set firewall.aegis_haos.src='lan'"
              "uci set firewall.aegis_haos.dest='forge'"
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
            ) (throw "Forge: openhab is missing from dhcpEntries") dhcpEntries;
          in
          [
            "uci set firewall.aegis_openhab=rule"
            "uci set firewall.aegis_openhab.name='Allow-Aegis-openHAB'"
            "uci set firewall.aegis_openhab.src='lan'"
            "uci set firewall.aegis_openhab.dest='forge'"
            "uci set firewall.aegis_openhab.dest_ip='${openhab.ip}'"
            "uci set firewall.aegis_openhab.dest_port='80 8443'"
            "uci set firewall.aegis_openhab.proto='tcp'"
            "uci set firewall.aegis_openhab.family='ipv4'"
            "uci set firewall.aegis_openhab.target='ACCEPT'"
          ];

        allowAegisFrigate =
          let
            frigate = lib.findFirst (
              entry: entry.name == "frigate"
            ) (throw "Forge: frigate is missing from dhcpEntries") dhcpEntries;
          in
          [
            "uci set firewall.aegis_frigate=rule"
            "uci set firewall.aegis_frigate.name='Allow-Aegis-Frigate'"
            "uci set firewall.aegis_frigate.src='lan'"
            "uci set firewall.aegis_frigate.dest='forge'"
            "uci set firewall.aegis_frigate.dest_ip='${frigate.ip}'"
            "uci set firewall.aegis_frigate.dest_port='80'"
            "uci set firewall.aegis_frigate.proto='tcp'"
            "uci set firewall.aegis_frigate.family='ipv4'"
            "uci set firewall.aegis_frigate.target='ACCEPT'"

            "uci set firewall.aegis_frigate_webrtc=rule"
            "uci set firewall.aegis_frigate_webrtc.name='Allow-Aegis-Frigate-WebRTC'"
            "uci set firewall.aegis_frigate_webrtc.src='lan'"
            "uci set firewall.aegis_frigate_webrtc.dest='forge'"
            "uci set firewall.aegis_frigate_webrtc.dest_ip='${frigate.ip}'"
            "uci set firewall.aegis_frigate_webrtc.dest_port='8555'"
            "uci set firewall.aegis_frigate_webrtc.proto='tcp udp'"
            "uci set firewall.aegis_frigate_webrtc.family='ipv4'"
            "uci set firewall.aegis_frigate_webrtc.target='ACCEPT'"
          ];
      in
      lib.flatten [
        allowAegisSSHToMnemon
        allowAegisHomeAssistant
        allowAegisOpenhab
        allowAegisFrigate
      ];
  };
}
