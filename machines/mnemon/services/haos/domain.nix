{ config, ... }:
let
  inherit (config.flake.constants) hosts services;
in
{
  flake.nixosMachineModules.mnemon-haos =
    { extras, pkgs, ... }:
    let
      inherit (import ./_storage.nix) disk nvram;

      firmware = {
        type = "hvm";
        arch = "x86_64";
        machine = "q35";
        boot = [ { dev = "hd"; } ];
        loader = {
          readonly = true;
          secure = false;
          type = "pflash";
          path = "${pkgs.OVMF.fd}/FV/OVMF_CODE.fd";
        };
        nvram = {
          template = "${pkgs.OVMF.fd}/FV/OVMF_VARS.fd";
          path = nvram;
        };
      };

      systemDisk = {
        type = "file";
        device = "disk";
        driver = {
          name = "qemu";
          type = "qcow2";
          cache = "none";
          discard = "unmap";
        };
        source.file = disk.path;
        target = {
          dev = "vda";
          bus = "virtio";
        };
      };
      configDiskSource = import ./supervisor/_config-disk.nix { inherit pkgs; };
      configDisk = {
        type = "file";
        device = "disk";
        driver = {
          name = "qemu";
          type = "raw";
        };
        source.file = toString configDiskSource;
        target = {
          dev = "vdb";
          bus = "virtio";
        };
        readonly = true;
      };

      networkInterface = {
        type = "bridge";
        source.bridge = hosts.mnemon.networking.bridges.forge;
        model.type = "virtio";
        mac.address = services.haos.mac;
      };

      guestAgent = {
        type = "unix";
        target = {
          type = "virtio";
          name = "org.qemu.guest_agent.0";
        };
      };

      domain = {
        type = "kvm";
        name = services.haos.name;
        uuid = "7fba1a45-f724-4e80-b1b4-e62b7fb2707d";
        memory = {
          count = 4;
          unit = "GiB";
        };
        vcpu.count = 2;
        cpu.mode = "host-passthrough";
        os = firmware;
        features = {
          acpi = { };
          apic = { };
        };

        devices = {
          emulator = "${pkgs.qemu_kvm}/bin/qemu-system-x86_64";
          disk = [
            systemDisk
            configDisk
          ];
          interface = networkInterface;
          channel = guestAgent;
          serial = {
            type = "pty";
            target.port = 0;
          };
          console = {
            type = "pty";
            target = {
              type = "serial";
              port = 0;
            };
          };
          rng = {
            model = "virtio";
            backend = {
              model = "random";
              source = "/dev/urandom";
            };
          };
        };
      };
    in
    {
      # This list is authoritative for domains on qemu:///system.
      virtualisation.libvirt.connections."qemu:///system".domains = [
        {
          active = true;
          # Keep an already-running HAOS guest running when its definition changes.
          # Apply hardware changes with a deliberate shutdown/start instead.
          restart = false;
          definition = extras.nixvirt.lib.domain.writeXML domain;
        }
      ];
    };
}
