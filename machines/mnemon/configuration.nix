{
  flake.nixosMachineModules.mnemon-base =
    { lib, pkgs, ... }:
    {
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
        htop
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
