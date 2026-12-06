{
  flake.nixosMachineModules.mnemon-frigate =
    { pkgs, lib, ... }:
    let
      cameraDefinitions = map import [
        ./_cameras/living-room-tv.nix
      ];
      configuration = (pkgs.formats.yaml { }).generate "frigate-config.yml" {
        version = "0.18-0";
        mqtt.enabled = false;
        cameras = lib.listToAttrs (
          map (camera: lib.nameValuePair camera.name camera.config) cameraDefinitions
        );
        detect.enabled = false;
        record.enabled = false;
        snapshots.enabled = false;

        auth.enabled = true;
        tls.enabled = false;
        networking.listen = {
          internal = "127.0.0.1:5000";
          external = 80;
        };
        go2rtc = {
          streams = lib.listToAttrs (
            map (camera: lib.nameValuePair camera.name [ camera.stream ]) cameraDefinitions
          );
          api.listen = "127.0.0.1:1984";
          rtsp.listen = "127.0.0.1:8554";
          webrtc = {
            listen = ":8555";
            candidates = [ "192.168.20.13:8555" ];
          };
        };
      };
    in
    {
      # Frigate keeps its database, authentication state, and certificates in /config.
      # Only replace the declarative configuration, leaving that runtime state intact.
      systemd.services.podman-frigate.preStart = ''
        install -m 0600 ${configuration} /var/lib/frigate/config/config.yml
      '';
    };
}
