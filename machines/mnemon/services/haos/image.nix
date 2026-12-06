{
  flake.nixosMachineModules.mnemon-haos =
    { pkgs, ... }:
    let
      storage = import ./_storage.nix;
      inherit (storage) stateDirectory disk;

      version = "18.4";
      haosImage = pkgs.fetchurl {
        url = "https://github.com/home-assistant/operating-system/releases/download/${version}/haos_ova-${version}.qcow2.xz";
        hash = "sha256-dW7EhbGxUwmcpT6Ipe69Y6gB1Wt5Gv5cbWPvlKNdwC0=";
      };

    in
    {
      systemd.services.haos-image = {
        description = "Provision the initial Home Assistant OS disk";
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = "qemu-libvirtd";
          Group = "qemu-libvirtd";
          StateDirectory = stateDirectory;
          StateDirectoryMode = "0750";
          UMask = "0077";
        };

        path = [
          pkgs.coreutils
          pkgs.qemu-utils
          pkgs.xz
        ];

        script = ''
          if [ -e "${disk.path}" ]; then
            exit 0
          fi

          temporaryDisk=$(mktemp "${disk.path}.XXXXXX")
          trap 'rm -f "$temporaryDisk"' EXIT

          xz --decompress --stdout "${haosImage}" > "$temporaryDisk"
          qemu-img resize -f qcow2 "$temporaryDisk" "${disk.size}"
          qemu-img check -f qcow2 "$temporaryDisk"

          ln "$temporaryDisk" "${disk.path}"
        '';
      };
    };
}
