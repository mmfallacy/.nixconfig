top: {
  flake.nixosMachineModules.mnemon-base =
    {
      config,
      extras,
      ...
    }:
    let
      username = "mmfallacy";
    in
    {
      custom.system.netbird-infra = {
        enable = true;
        user = username;
      };

      hjem.users.${username} = rec {
        directory = config.users.users.${username}.home;

        imports = [
          top.config.flake.hjemConfigs.mnemon-base
        ];

        environment.sessionVariables = {
          TERMINAL = "kitty";
          EDITOR = "nvim";
          FLAKE = "${directory}/.nixconfig";
        };

        custom.quickenable.hjem.modules = [
          "zsh"
          "git"
          "direnv"
          "starship"
          "fastfetch"
          "hstr"
          "kitty"
          "any-nix-shell"
          "eza"
        ];

        custom.multi-user-git = {
          enable = true;
          users = [
            {
              inherit username;
              email = "noreply@mnstrl.xyz";
              signingKey = "~/.ssh/id_ed25519";
              authKey = "~/.ssh/id_ed25519";
            }
          ];
        };

        packages = [ extras.nixnvim.neovim ];

      };

      users.users.${username} = {
        isNormalUser = true;
        description = "Michael M.";
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
        useDefaultShell = true;
        openssh.authorizedKeys.keys = [
          top.config.flake.constants.ssh.publicKeys.minima
        ];
      };
    };

}
