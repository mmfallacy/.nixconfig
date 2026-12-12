{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
  inherit (config.flake.constants.ssh) publicKeys;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    users.users.root = {
      hashedPassword = "!";
      openssh.authorizedKeys.keys = [
        publicKeys.mnemon
        publicKeys.minima
      ];
    };

    services.openssh = {
      enable = true;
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
