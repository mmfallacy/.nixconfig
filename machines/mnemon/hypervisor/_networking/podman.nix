{ pkgs, lib, ... }:
{
  systemd.sockets.netavark-dhcp-proxy = {
    description = "Netavark DHCP proxy socket";
    wantedBy = [ "sockets.target" ];
    socketConfig = {
      ListenStream = "/run/podman/nv-proxy.sock";
      SocketMode = "0660";
    };
  };

  systemd.services.netavark-dhcp-proxy = {
    description = "Netavark DHCP proxy service";
    requires = [ "netavark-dhcp-proxy.socket" ];
    after = [ "netavark-dhcp-proxy.socket" ];
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      Type = "exec";
      ExecStart = "${pkgs.netavark}/bin/netavark dhcp-proxy -a 30";
    };
  };

  systemd.services.container-lan-network = {
    description = "Attach the shared container network to the Rune LAN";
    requires = [ "sys-subsystem-net-devices-br0.device" ];
    wants = [ "network-online.target" ];
    after = [
      "sys-subsystem-net-devices-br0.device"
      "network-online.target"
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStop = "${lib.getExe pkgs.podman} network rm rune-lan";
    };
    path = [ pkgs.podman ];
    script = ''
      # Recreate only this managed network so IPAM changes take effect.
      # Without --force, removal fails safely if a container still uses it.
      if podman network exists rune-lan; then
        podman network rm rune-lan
      fi

      podman network create \
        --driver bridge \
        --interface-name br0 \
        --opt mode=unmanaged \
        --ipam-driver dhcp \
        --disable-dns \
        --dns 192.168.20.1 \
        rune-lan
    '';
  };
}
