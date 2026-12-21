{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
in
{
  flake.nixosMachineModules.mnemon-agentzero =
    { lib, pkgs, ... }:
    let
      image = pkgs.dockerTools.pullImage rec {
        imageName = "agent0ai/agent-zero";
        # v3 preview (pre-v3.7), linux/amd64
        imageDigest = "sha256:7111014ef940c7f6117fdc2543ff48070a7fd57a50ec4ee2d4c223287832c8b7";
        sha256 = "sha256-Su2sWXC82bikyLgMEyDL/eligmNPEvvqWpcYhwt3jqo=";
        finalImageName = "localhost/agentzero";
        finalImageTag = lib.removePrefix "sha256:" imageDigest;
        os = "linux";
        arch = "amd64";
      };
      imageShare = "/run/agentzero-image";
    in
    {
      systemd.services."microvm@${agentzero.name}".restartTriggers = [ image ];

      # Expose the original store archive only inside the virtiofsd mount namespace.
      systemd.services."microvm-virtiofsd@${agentzero.name}".serviceConfig = {
        RuntimeDirectory = "agentzero-image";
        BindReadOnlyPaths = [ "${image}:${imageShare}/image.tar" ];
      };

      microvm.vms.${agentzero.name}.config = {
        virtualisation.oci-containers.containers.agentzero.image = "localhost/agentzero:${image.imageTag}";
        microvm.shares = [
          {
            proto = "virtiofs";
            tag = "agentzero-image";
            source = imageShare;
            mountPoint = "/mnt/agentzero-image";
            readOnly = true;
          }
        ];
      };
    };
}
