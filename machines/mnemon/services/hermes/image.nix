{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes =
    { lib, pkgs, ... }:
    let
      image = pkgs.dockerTools.pullImage rec {
        imageName = "nousresearch/hermes-agent";
        imageDigest = "sha256:5fa4f8ea8cdf7d9067d31a4aeb62cb60fd561ad1dc97c62f7943ff447ddaba5c";
        sha256 = "sha256-mcUKtpKjdw32M61ABkvF6zsZi49ZqkXOKH3RnPCK6TA=";
        finalImageName = "localhost/hermes";
        finalImageTag = lib.removePrefix "sha256:" imageDigest;
        os = "linux";
        arch = "amd64";
      };
      sandboxImage = pkgs.dockerTools.pullImage rec {
        imageName = "nousresearch/hermes-sandbox";
        imageDigest = "sha256:5b71f75c0c834f6dc1804916496b0c6f6d0faab49fdf67529fd85a0e331a5210";
        sha256 = "sha256-pVMNOtAz57DwXSycjxi715gII5cVGtF86QaVXDwk2fE=";
        finalImageName = "localhost/hermes-sandbox";
        finalImageTag = lib.removePrefix "sha256:" imageDigest;
        os = "linux";
        arch = "amd64";
      };
      imageShareDirectory = pkgs.runCommand "hermes-image-share" { } ''
        mkdir -p "$out/execution"
        cp --reflink=auto "${image}" "$out/${image.imageTag}.tar"
        cp --reflink=auto "${sandboxImage}" "$out/execution/${sandboxImage.imageTag}.tar"
      '';
    in
    {
      systemd.services."microvm@${hermes.name}".restartTriggers = [ imageShareDirectory ];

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
