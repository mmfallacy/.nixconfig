{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config =
    {
      lib,
      pkgs,
      ...
    }:
    let
      podman = lib.getExe pkgs.podman;
      imageMount = "/mnt/mausbot-image";
      imageRepository = "localhost/openmausbot-engines";
      deployedImage = "${imageRepository}:deployed";
    in
    {
      virtualisation.oci-containers = {
        backend = "podman";
        containers.openmausbot = {
          # Resolve the version from the share, not the guest OS closure.
          image = deployedImage;
          pull = "never";
          environment = {
            OMB_PUBLIC_URL = "https://${mausbot.domain}";
          };
          volumes = [ "/var/lib/openmausbot:/data" ];
          extraOptions = [
            # v0.1.57 binds loopback only. Share the *guest's* network so its
            # native proxy can reach it; never publish the owner-trusting port.
            "--network=host"
            "--init"
            "--cap-drop=ALL"
            "--security-opt=no-new-privileges"
            "--memory=3g"
            "--cpus=2"
            "--pids-limit=1024"
            "--shm-size=256m"
          ];
        };
      };

      # Persist the entire container HOME, including engine credentials.
      # Numeric ownership matches the pinned image's default maus account.
      systemd.tmpfiles.rules = [
        "d /var/lib/openmausbot 0700 1001 1001 -"
      ];

      # The runtime must not start before its directories and disk are ready.
      systemd.services.podman-openmausbot = {
        requires = [ "systemd-tmpfiles-setup.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        unitConfig.RequiresMountsFor = [
          "/var/lib/openmausbot"
          "/var/lib/containers"
          imageMount
        ];
        preStart = lib.mkBefore ''
          archives=( ${imageMount}/*.tar )
          if [ "''${#archives[@]}" -ne 1 ] || [ ! -f "''${archives[0]}" ]; then
            echo "Expected exactly one Mausbot image archive in ${imageMount}" >&2
            exit 1
          fi
          archive="''${archives[0]}"
          image_tag="''${archive##*/}"
          image_tag="''${image_tag%.tar}"
          if [[ ! "$image_tag" =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,127}$ ]]; then
            echo "Invalid Mausbot image tag: $image_tag" >&2
            exit 1
          fi
          image_ref="${imageRepository}:$image_tag"

          if ${podman} image exists "$image_ref"; then
            echo "Image already loaded: $image_ref"
          else
            echo "Loading image: $image_ref"
            ${podman} load --input "$archive"
          fi

          # Verify the exact version before updating the local runtime tag.
          ${podman} image exists "$image_ref"
          ${podman} tag "$image_ref" ${lib.escapeShellArg deployedImage}
        '';
      };
    };
}
