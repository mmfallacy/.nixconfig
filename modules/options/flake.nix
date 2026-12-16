{ lib, ... }:
let
  inherit (lib) mkOption;
  inherit (lib.types)
    anything
    attrsOf
    deferredModule
    lazyAttrsOf
    raw
    ;
in
{
  options.flake = {
    constants = mkOption {
      type = lazyAttrsOf anything;
      default = { };
      description = "Shared constants available to flake-parts modules via config.flake.constants";
    };

    # Previously, machine modules are within nixosModules prefixed with "machine-"
    # Since all.nix dynamically imports all modules to place in scope, all machine
    # modules are unintentionally evaluated as they are not gated by an enabled option.
    nixosMachineModules = mkOption {
      type = attrsOf deferredModule;
      default = { };
      description = "NixOS machine configuration modules";
    };

    hjemModules = mkOption {
      type = attrsOf deferredModule;
      default = { };
      description = "Hjem modules for user-level packages";
    };

    darwinModules = mkOption {
      type = attrsOf deferredModule;
      default = { };
      description = "Nix-darwin modules for system-level packages";
    };

    hjemProfiles = mkOption {
      type = attrsOf deferredModule;
      default = { };
      description = "Hjem profiles that compose hjem modules to build user profiles";
    };

    hjemConfigs = mkOption {
      type = attrsOf deferredModule;
      default = { };
      description = "Hjem configs are machine-specific hjem overrides";
    };

    nuciConfigs = mkOption {
      type = attrsOf deferredModule;
      default = { };
      description = "Nuci configs are modules that dictate an openwrt setup via nuci/openwrt-nix";
    };

    infrastructureConfig = mkOption {
      type = attrsOf deferredModule;
      default = { };
      description = "Terranix configuration modules keyed by infrastructure target";
    };

    lib = mkOption {
      type = lazyAttrsOf raw;
      default = { };
      description = "Library functions which require pkgs";
    };

  };
}
