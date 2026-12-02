{ pkgs, ... }:
let
  configuration = (pkgs.formats.yaml { }).generate "frigate-config.yml" {
    version = "0.18-0";
    mqtt.enabled = false;
    cameras = { };
    detectors = { };
    detect.enabled = false;
    record.enabled = false;
    snapshots.enabled = false;

    auth.enabled = true;
    tls.enabled = true;
    networking.listen = {
      internal = "127.0.0.1:5000";
      external = 8971;
    };
    go2rtc = {
      streams = { };
      api.listen = "127.0.0.1:1984";
      rtsp.listen = "127.0.0.1:8554";
      webrtc.listen = "127.0.0.1:8555";
    };
  };
in
{
  # Frigate keeps its database, authentication state, and certificates in /config.
  # Only replace the declarative configuration, leaving that runtime state intact.
  systemd.services.podman-frigate.preStart = ''
    install -m 0600 ${configuration} /var/lib/frigate/config/config.yml
  '';
}
