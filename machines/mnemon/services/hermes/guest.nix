{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    networking.hostName = hermes.hostname;
    time.timeZone = "Asia/Manila";
    system.stateVersion = "26.05";

    microvm = {
      hypervisor = "qemu";
      vcpu = 2;
      mem = 4096;
      socket = "control.sock";
      shares = [ ];

      # Only /var persists; this disk is separate from Mausbot's state.img.
      volumes = [
        {
          image = "state.img";
          mountPoint = "/var";
          size = 32768;
          fsType = "ext4";
        }
      ];
    };
  };
}
