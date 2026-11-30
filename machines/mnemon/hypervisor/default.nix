{
  flake.nixosMachineModules.mnemon-hypervisor = { extras, ... }: {
    imports = [
      extras.nixvirt.nixosModules.default
      ./_networking
      ./_guests/haos
      ./_guests/openhab
    ];

    virtualisation.libvirt.enable = true;
    virtualisation.libvirtd.qemu.runAsRoot = false;
  };
}
