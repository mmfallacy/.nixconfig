{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config =
    { extras, pkgs, ... }:
    let
      inherit (extras) pkgs-unstable;
      baseImage = pkgs.dockerTools.pullImage {
        imageName = "ghcr.io/milind-soni/openmausbot";
        # The amd64 manifest of the published v0.1.57 image.
        imageDigest = "sha256:5d18b42f53ba2ee465087b7db86f41224567bdc201d778419568db04fc83912d";
        sha256 = "sha256-K5MpMHdpKa7YmznunpxzuxQVlkOeB536UxRVRCqDjO4=";
        finalImageTag = "v0.1.57";
        os = "linux";
        arch = "amd64";
      };
      engineRoot = pkgs.buildEnv {
        name = "openmausbot-engine-root";
        paths = with pkgs-unstable; [
          claude-code
          codex
          opencode
        ];
        pathsToLink = [ "/bin" ];
        extraPrefix = "/opt/engines";
      };
      image = pkgs.dockerTools.buildLayeredImage {
        name = "localhost/openmausbot-engines";
        tag = "v0.1.57";
        fromImage = baseImage;
        contents = [ engineRoot ];
        # dockerTools inherits the base Env, but not its other image metadata.
        config = {
          User = "maus";
          WorkingDir = "/app";
          Entrypoint = [ "docker-entrypoint.sh" ];
          Cmd = [
            "node"
            "dist-server/index.js"
          ];
          Env = [
            "PATH=/opt/engines/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
          ];
          Volumes."/data" = { };
          Healthcheck = {
            Test = [
              "CMD-SHELL"
              "curl -sf http://127.0.0.1:8799/api/health | grep -q openmausbot"
            ];
            Interval = 30000000000;
            Timeout = 5000000000;
            StartPeriod = 20000000000;
            Retries = 3;
          };
        };
      };
    in
    {
      virtualisation.oci-containers.containers.openmausbot = {
        image = "localhost/openmausbot-engines:v0.1.57";
        imageFile = image;
      };
    };
}
