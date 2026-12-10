{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw =
    { pkgs, ... }:
    let
      imageRepository = "localhost/openclaw";
      baseImage = pkgs.dockerTools.pullImage {
        imageName = "ghcr.io/openclaw/openclaw";
        imageDigest = "sha256:d6f5e43761611c00f186b8ed2b22c8f13ac547e87b4204fe7248a28bee7c4328";
        sha256 = "sha256-uyu8UFryTpjxfUICG/N0YxL0JB1cSDaKV3xR/Z7thjc=";
        finalImageName = imageRepository;
        os = "linux";
        arch = "amd64";
      };

      toolsRoot = pkgs.buildEnv {
        name = "openclaw-tool-root";
        paths = [ ];
        pathsToLink = [ "/bin" ];
        extraPrefix = "/opt/tools";
      };

      image = pkgs.dockerTools.buildLayeredImage {
        name = imageRepository;
        compressor = "none";
        fromImage = baseImage;
        contents = [ toolsRoot ];
        # dockerTools inherits the base Env, but not its other image metadata.
        config = {
          User = "node";
          WorkingDir = "/app";
          Entrypoint = [
            "tini"
            "-s"
            "--"
            "node"
            "/app/docker-entrypoint.mjs"
          ];
          Cmd = [
            "node"
            "openclaw.mjs"
            "gateway"
          ];
          Env = [
            "PATH=/opt/tools/bin:/home/node/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
          ];
          Healthcheck = {
            Test = [
              "CMD"
              "node"
              "dist/docker-healthcheck.js"
            ];
            Interval = 180000000000;
            Timeout = 10000000000;
            StartPeriod = 15000000000;
            Retries = 3;
          };
        };
      };
      imageShareDirectory = pkgs.runCommand "openclaw-image-share" { } ''
        mkdir -p "$out"
        cp --reflink=auto "${image}" "$out/${image.imageTag}.tar"
      '';
      imageMount = "/mnt/openclaw-image";
    in
    {
      # Keep the archive built, deployable, and GC-rooted on Mnemon without
      # pulling its closure into the guest's embedded store image.
      system.extraDependencies = [ imageShareDirectory ];

      microvm.vms.${openclaw.name}.config = {
        microvm.shares = [
          {
            proto = "virtiofs";
            tag = "openclaw-image";
            source = builtins.unsafeDiscardStringContext "${imageShareDirectory}";
            mountPoint = imageMount;
            readOnly = true;
          }
        ];
      };
    };
}
