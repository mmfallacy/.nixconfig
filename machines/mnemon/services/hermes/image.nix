{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes =
    { pkgs, ... }:
    let
      # Official stable v1.0.2, pinned to its Linux/amd64 manifest.
      imageTag = "v1.0.2-5fa4f8ea8cdf";
      image = pkgs.dockerTools.pullImage {
        imageName = "nousresearch/hermes-agent";
        imageDigest = "sha256:5fa4f8ea8cdf7d9067d31a4aeb62cb60fd561ad1dc97c62f7943ff447ddaba5c";
        sha256 = "sha256-jsClDjfJnjv0kz9niPv+8AxZufefEtQnVPqlYuGQmwo=";
        finalImageName = "localhost/hermes";
        finalImageTag = imageTag;
        os = "linux";
        arch = "amd64";
      };
      imageShareDirectory = pkgs.runCommand "hermes-image-share" { } ''
        mkdir -p "$out"
        cp --reflink=auto "${image}" "$out/${imageTag}.tar"
      '';
    in
    {
      # Retain the archive on Mnemon without embedding it in the guest store.
      system.extraDependencies = [ imageShareDirectory ];

      microvm.vms.${hermes.name}.config.microvm.shares = [
        {
          proto = "virtiofs";
          tag = "hermes-image";
          source = builtins.unsafeDiscardStringContext "${imageShareDirectory}";
          mountPoint = "/mnt/hermes-image";
          readOnly = true;
        }
      ];
    };
}
