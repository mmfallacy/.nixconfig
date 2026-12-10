{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot =
    {
      extras,
      pkgs,
      ...
    }:
    let
      inherit (extras) pkgs-unstable;
      openmausbot-cli = pkgs-unstable.writeShellScriptBin "openmausbot" ''
        exec node /app/dist-server/openmausbot.js "$@"
      '';

      imageRepository = "localhost/openmausbot-engines";
      baseImage = pkgs.dockerTools.pullImage {
        imageName = "ghcr.io/milind-soni/openmausbot";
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
          openmausbot-cli
        ];
        pathsToLink = [ "/bin" ];
        extraPrefix = "/opt/engines";
      };

      image = pkgs.dockerTools.buildLayeredImage {
        name = imageRepository;
        compressor = "none";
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
      imageShareDirectory = pkgs.runCommand "openmausbot-image-share" { } ''
        # Put image into a directory so we can share it.
        mkdir -p "$out"
        ln "${image}" "$out/${image.imageTag}.tar"
      '';
    in
    {
      # systemd.services."microvm@${mausbot.name}".restartTriggers = [ imageShareDirectory ];

      microvm.vms.${mausbot.name}.config.microvm.shares = [
        {
          proto = "virtiofs";
          tag = "mausbot-image";
          source = "${imageShareDirectory}";
          mountPoint = "/mnt/mausbot-image";
          readOnly = true;
        }
      ];
    };
}
