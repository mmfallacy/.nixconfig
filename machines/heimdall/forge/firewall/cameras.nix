{
  flake.nuciConfigs.heimdall = { lib, ... }: {
    uci.rawUci =
      let
        services = import ../dhcp/_services.nix;
        cameras = import ../../rune/dhcp/_cctv.nix;
        frigate = lib.findFirst (
          entry: entry.name == "frigate"
        ) (throw "Forge: frigate is missing from dhcpEntries") services;
      in
      lib.concatMap (
        camera:
        let
          section = "forge_frigate_${lib.replaceStrings [ "-" ] [ "_" ] camera.name}";
        in
        [
          "uci set firewall.${section}=rule"
          "uci set firewall.${section}.name='Allow-Frigate-RTSP-${camera.name}'"
          "uci set firewall.${section}.src='forge'"
          "uci set firewall.${section}.src_ip='${frigate.ip}'"
          "uci set firewall.${section}.dest='rune'"
          "uci set firewall.${section}.dest_ip='${camera.ip}'"
          "uci set firewall.${section}.dest_port='554'"
          "uci set firewall.${section}.proto='tcp'"
          "uci set firewall.${section}.family='ipv4'"
          "uci set firewall.${section}.target='ACCEPT'"
        ]
      ) cameras;
  };
}
