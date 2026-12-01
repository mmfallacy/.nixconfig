{
  name = "Living room TV";
  location = "Living room";
  uid = "ipcamera:onvif:living_room_tv";
  itemPrefix = "LivingRoomTV";

  config = {
    ipAddress = "192.168.20.21";
    onvifPort = 2020;
    port = 2020;
    # Temporary credentials: visible in the source and Nix store.
    username = "cam-living-room-tv";
    password = "Unleash-Empathic-Giveaway5";
    ffmpegLocation = "/usr/local/bin/ffmpeg";
    ffmpegInput = "rtsp://192.168.20.21:554/stream1";
    snapshotUrl = "ffmpeg";
  };
}
