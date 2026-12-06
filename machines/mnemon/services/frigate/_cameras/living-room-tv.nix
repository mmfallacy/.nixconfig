let
  name = "cam-living-room-tv";
  # Temporary credentials: visible in the source and generated Nix store config.
  connection = {
    ipAddress = "192.168.20.21";
    username = "cam-living-room-tv";
    password = "Unleash-Empathic-Giveaway5";
  };
in
{
  inherit name;
  stream = "rtsp://${connection.username}:${connection.password}@${connection.ipAddress}:554/stream1";

  config = {
    friendly_name = "Living room TV";
    ffmpeg.inputs = [
      {
        # Decode the relay, not a second connection to the camera.
        path = "rtsp://127.0.0.1:8554/${name}";
        input_args = "preset-rtsp-restream";
        roles = [ "detect" ];
      }
    ];
    # The detect input still supplies frames for motion with object detection off.
    detect = {
      enabled = false;
      fps = 5;
    };
    motion.enabled = true;
    live.streams."Living room TV" = name;
  };
}
