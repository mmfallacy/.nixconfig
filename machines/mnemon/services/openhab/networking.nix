{
  flake.nixosMachineModules.mnemon-openhab =
    let
      # Keep these values in sync with Heimdall's Rune reservation.
      ip = "192.168.20.12";
      mac = "02:15:9b:87:0a:08";
    in
    {
      virtualisation.oci-containers.containers.openhab = {
        hostname = "mnemon-openhab";
        networks = [ "rune-lan" ];
        extraOptions = [
          "--ip=${ip}"
          "--mac-address=${mac}"
        ];
      };

      systemd.services.podman-openhab = {
        requires = [
          "container-lan-network.service"
        ];
        after = [
          "container-lan-network.service"
        ];
        partOf = [ "container-lan-network.service" ];
      };
    };
}
