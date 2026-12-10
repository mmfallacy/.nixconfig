{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config =
    {
      extras,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (extras) pkgs-unstable;
      openmausbot-cli = pkgs-unstable.writeShellScriptBin "openmausbot" ''
        exec node /app/dist-server/openmausbot.js "$@"
      '';

      podman = lib.getExe pkgs.podman;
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
      imageRef = "${imageRepository}:${image.imageTag}";
    in
    {
      virtualisation.oci-containers.containers.openmausbot = {
        image = imageRef;
        pull = "never";
      };

      systemd.services.podman-openmausbot.preStart = lib.mkBefore ''
        image_ref=${lib.escapeShellArg imageRef}

         if ${podman} image exists "$image_ref"; then
           echo "Image already loaded: $image_ref"
           exit 0
         fi

         echo "Loading image: $image_ref"
         ${podman} load --input ${lib.escapeShellArg (toString image)}

         # Verify that the archive loaded the tag this service will run.
         ${podman} image exists "$image_ref"
      '';
    };
}
