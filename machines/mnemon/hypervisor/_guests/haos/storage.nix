rec {
  stateDirectory = "haos";
  disk = {
    path = "/var/lib/${stateDirectory}/haos.qcow2";
    size = "32G";
  };
  nvram = "/var/lib/${stateDirectory}/haos.nvram";
}
