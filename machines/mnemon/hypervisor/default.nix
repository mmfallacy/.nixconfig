{
  flake.nixosMachineModules.mnemon-hypervisor = { extras, ... }: {
    imports = [
      extras.nixvirt.nixosModules.default
    ];

    virtualisation.libvirt.enable = true;
    virtualisation.libvirt.connections."qemu:///system".domains = [ ];
    virtualisation.libvirtd.qemu.runAsRoot = false;
  };
}
