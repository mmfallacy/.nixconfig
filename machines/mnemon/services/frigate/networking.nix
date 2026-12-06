{
  flake.nixosMachineModules.mnemon-frigate =
    let
      # Add the matching Heimdall reservation during Phase 2.
      ip = "192.168.20.13";
      mac = "02:15:9b:87:0a:09";
    in
    {
      virtualisation.oci-containers.containers.frigate = {
        hostname = "mnemon-frigate";
        networks = [ "rune-lan" ];
        extraOptions = [
          "--ip=${ip}"
          "--mac-address=${mac}"
        ];
      };

      systemd.services.podman-frigate = {
        requires = [ "container-lan-network.service" ];
        after = [ "container-lan-network.service" ];
        partOf = [ "container-lan-network.service" ];
      };
    };
}
