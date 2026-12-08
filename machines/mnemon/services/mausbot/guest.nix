{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config = {
    networking.hostName = mausbot.hostname;
    time.timeZone = "Asia/Manila";
    system.stateVersion = "26.05";

    microvm = {
      hypervisor = "qemu";
      vcpu = 2;
      mem = 4096;
      socket = "control.sock";

      # Embed the guest's store in its image; do not expose host directories.
      shares = [ ];
    };
  };
}
