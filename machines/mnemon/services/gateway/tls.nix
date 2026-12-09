{
  flake.nixosMachineModules.mnemon-gateway =
    { pkgs, ... }:
    let
      # PR #3, pinned to its base/head commits; only the provider code is needed.
      # https://github.com/libdns/spaceship/pull/3
      patch = pkgs.fetchpatch {
        name = "spaceship-acme-pr3.patch";
        url = "https://github.com/libdns/spaceship/compare/7b0d45139f9ef71bbbe9227a25e06416151dcba8...031629080d3f67d7d3dd3e28208dd13a85820e6b.diff";
        hash = "sha256-yChDyae4MY2ilqf8ZqcjuXxWZRBOhoUvzNhuyG/EZBg=";
        stripLen = 1;
        extraPrefix = "vendor/github.com/libdns/spaceship/";
        includes = [ "vendor/github.com/libdns/spaceship/conversions.go" ];
      };
    in
    {
      services.caddy = {
        package =
          (pkgs.caddy.withPlugins {
            plugins = [ "github.com/caddy-dns/spaceship@v1.0.0" ];
            hash = "sha256-J6o4cxBdL18iWWiyv2cgzc1PKTPxzQllkcoJcOSuJcQ=";
          }).overrideAttrs
            (previous: {
              patches = (previous.patches or [ ]) ++ [ patch ];
            });
        globalConfig = ''
          acme_dns spaceship {
            api_key {env.LIBDNS_SPACESHIP_APIKEY}
            api_secret {env.LIBDNS_SPACESHIP_APISECRET}
          }
        '';
      };
    };
}
