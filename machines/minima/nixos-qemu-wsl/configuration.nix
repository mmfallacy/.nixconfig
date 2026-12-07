top: {
  flake.nixosMachineModules.minima-nixos-qemu-wsl =
    { pkgs, ... }:
    {

      custom.system.grub.enable = true;
      environment.systemPackages = [ pkgs.sshfs ];

      networking.firewall.allowedTCPPorts = [ 7420 ];

      system.stateVersion = "25.05";
    };
}
