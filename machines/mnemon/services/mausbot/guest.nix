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

      # Relative images live in /var/lib/microvms/mausbot and survive VM updates.
      # Only /var is persistent; the guest's root filesystem remains ephemeral.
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
