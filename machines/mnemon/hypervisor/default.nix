{
  flake.nixosMachineModules.mnemon-hypervisor = { extras, ... }: {
    imports = [
      extras.nixvirt.nixosModules.default
    ];

    virtualisation.libvirt.enable = true;
    virtualisation.libvirtd.qemu.runAsRoot = false;
  };
}
