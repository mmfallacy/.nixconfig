top: {
  flake.nixosMachineModules.mnemon-base =
    { lib, pkgs, ... }:
    {
      # Import is good as enable. Wrap in enable option if we require exclusive assertions or module options.
      imports = [
        top.config.flake.nixosMachineModules.mnemon-gateway
        top.config.flake.nixosMachineModules.mnemon-frigate
        top.config.flake.nixosMachineModules.mnemon-openhab
        top.config.flake.nixosMachineModules.mnemon-hermes
        top.config.flake.nixosMachineModules.mnemon-agentzero
        # top.config.flake.nixosMachineModules.mnemon-mausbot
        # top.config.flake.nixosMachineModules.mnemon-openclaw
        # top.config.flake.nixosMachineModules.mnemon-haos
      ];

      custom.quickenable.system.modules = [
        "core"
        "nix"
        "mango"
        "systemd-boot"
        "locale-en-PH"
        "weston"
        "nh"
        "ly"
        "clipsync"
      ];

      environment.systemPackages = with pkgs; [
        age
        rsync
        btop
      ];

      time.timeZone = "Asia/Manila";

      services.openssh = {
        enable = true;
        openFirewall = true;
      };

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      system.stateVersion = "25.05";
    };
}
