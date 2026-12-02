{
  flake.nixosMachineModules.mnemon-hypervisor = { extras, ... }: {
    imports = [
      extras.nixvirt.nixosModules.default
      ./_networking
      ./_guests/frigate
      ./_guests/openhab
    ];

    virtualisation.libvirt.enable = true;
    virtualisation.libvirtd.qemu.runAsRoot = false;
  };
}
