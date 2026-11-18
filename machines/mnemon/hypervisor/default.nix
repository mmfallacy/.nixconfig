{
  flake.nixosMachineModules.mnemon-hypervisor = { extras, ... }: {
    imports = [
      extras.nixvirt.nixosModules.default
      ./_networking.nix
      ./_guests/haos
    ];

    # TODO: Add the microvm.nix input and import its NixOS host module here.
    # Register NixOS guests with microvm.vms.<name>.config, importing their
    # local guest modules (e.g. ./_guests/services), not mnemon-base hardware.
    # Choose autostart explicitly once the guests are ready.

    virtualisation.libvirt.enable = true;
    virtualisation.libvirtd.qemu.runAsRoot = false;
  };
}
