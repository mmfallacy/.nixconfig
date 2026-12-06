{
  flake.nixosMachineModules.mnemon-haos = {
    systemd.services.nixvirt = {
      requires = [ "haos-image.service" ];
      wants = [ "network-online.target" ];
      after = [
        "haos-image.service"
        "network-online.target"
      ];
    };
  };
}
