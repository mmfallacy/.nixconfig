{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
  inherit (config.flake.constants.ssh) publicKeys;
  inherit (config.flake.constants.hosts) mnemon;
in
{
  flake.nixosMachineModules.mnemon-openclaw.microvm.vms.${openclaw.name}.config = {
    users.users.root = {
      hashedPassword = "!";
      openssh.authorizedKeys.keys = [
        publicKeys.mnemon
        publicKeys.minima
      ];
    };

    services.openssh = {
      enable = true;
      openFirewall = false;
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

    # Also restrict SSH at the guest, including same-Loki peers.
    networking.nftables.enable = true;
    networking.firewall.extraInputRules = ''
      ip saddr ${mnemon.ip}/32 tcp dport 22 accept
    '';
  };
}
