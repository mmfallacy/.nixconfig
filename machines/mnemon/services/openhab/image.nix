{
  flake.nixosMachineModules.mnemon-openhab =
    { pkgs, ... }:
    let
      baseImage = pkgs.dockerTools.pullImage {
        imageName = "openhab/openhab";
        imageDigest = "sha256:78bb11484098841c7a58fe101507b423d007ca0d17623dd2eea8fa26816a0f81";
        sha256 = "sha256-nepfs03lqjM2hOyob/Hohng/e9JtOmOMbfcTU+6r5GA=";
        finalImageTag = "5.2.5-debian";
      };
      extraPackages = pkgs.buildEnv {
        name = "openhab-extra-packages";
        pathsToLink = [ "/bin" ];
        extraPrefix = "/usr/local";
        paths = [ ];
      };
    in
    {
      virtualisation.oci-containers.containers.openhab = {
        image = "openhab-local:5.2.5";
        imageFile = pkgs.dockerTools.buildLayeredImage {
          name = "openhab-local";
          tag = "5.2.5";
          fromImage = baseImage;
          contents = [ extraPackages ];

          # Inherit the upstream environment and preserve its startup command.
          config = {
            WorkingDir = "/openhab";
            Entrypoint = [ "/entrypoint" ];
            Cmd = [
              "su-exec"
              "openhab"
              "tini"
              "-s"
              "./start.sh"
            ];
          };
        };
      };
    };
}
