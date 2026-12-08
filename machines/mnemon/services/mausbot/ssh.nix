{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
  inherit (config.flake.constants.ssh) publicKeys;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config = {
    # No password or automatic console login on this network-connected guest.
    users.users.root = {
      hashedPassword = "!";
      openssh.authorizedKeys.keys = [
        publicKeys.mnemon
        publicKeys.minima
      ];
    };
    services.openssh = {
      enable = true;
      # Keep the guest's SSH identity on the persistent disk across rebuilds.
      hostKeys = [
        {
          type = "ed25519";
          path = "/var/lib/ssh/ssh_host_ed25519_key";
        }
      ];
      settings = {
        PermitRootLogin = "prohibit-password";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
    };
  };
}
