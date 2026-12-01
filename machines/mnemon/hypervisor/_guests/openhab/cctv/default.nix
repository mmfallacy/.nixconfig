{ pkgs, lib, ... }:
let
  cameraDefinitions = map import [
    ./living-room-tv.nix
  ];
  addons = pkgs.writeText "openhab-addons.cfg" ''
    binding = ipcamera
  '';
  cameras = (pkgs.formats.yaml { }).generate "openhab-cctv.yaml" {
    version = 1;
    things = lib.listToAttrs (
      map (
        camera:
        lib.nameValuePair camera.uid {
          label = "${camera.name} camera";
          inherit (camera) location config;
        }
      ) cameraDefinitions
    );
    items = lib.mergeAttrsList (
      map (camera: {
        "${camera.itemPrefix}_Stream" = {
          type = "String";
          label = "${camera.location} live view";
          channel = "${camera.uid}:hlsUrl";
        };
        "${camera.itemPrefix}_Motion" = {
          type = "Group";
          label = "${camera.location} motion";
          group = {
            type = "Switch";
            function = "OR";
            parameters = [
              "ON"
              "OFF"
            ];
          };
        };
        "${camera.itemPrefix}_VideoMotion" = {
          type = "Switch";
          groups = [ "${camera.itemPrefix}_Motion" ];
          channel = "${camera.uid}:motionAlarm";
        };
        "${camera.itemPrefix}_CellMotion" = {
          type = "Switch";
          groups = [ "${camera.itemPrefix}_Motion" ];
          channel = "${camera.uid}:cellMotionAlarm";
        };
      }) cameraDefinitions
    );
    pages.cctv = import ./page.nix cameraDefinitions;
  };
in
{
  # Keep writable copies: the image's entrypoint recursively chowns /openhab.
  systemd.services.podman-openhab.preStart = ''
    conf=/var/lib/openhab/conf
    install -d -o openhab -g openhab -m 0750 "$conf/services" "$conf/yaml"
    install -o openhab -g openhab -m 0640 ${addons} "$conf/services/addons.cfg"
    install -o openhab -g openhab -m 0640 ${cameras} "$conf/yaml/cctv.yaml"
  '';
}
