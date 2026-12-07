{ camera }:
let
  # Temporary credentials: visible in the source and generated Nix store config.
  connection = {
    ipAddress = camera.ip;
    username = "cam-living-room-tv";
    password = "Unleash-Empathic-Giveaway5";
  };
in
{
  name = camera.name;
  stream = "rtsp://${connection.username}:${connection.password}@${connection.ipAddress}:${toString camera.rtspPort}/${camera.streamPath}";

  config = {
    friendly_name = camera.displayName;
    ffmpeg.inputs = [
      {
        # Decode the relay, not a second connection to the camera.
        path = "rtsp://127.0.0.1:8554/${camera.name}";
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
    live.streams.${camera.displayName} = camera.name;
  };
}
