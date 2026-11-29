{ pkgs }:

# HAOS imports authorized_keys from a filesystem labelled CONFIG at boot.
# This image contains only a public key and is safe to keep in the Nix store.
pkgs.runCommand "haos-config.img"
  {
    nativeBuildInputs = [
      pkgs.dosfstools
      pkgs.mtools
    ];
  }
  ''
    truncate -s 16M "$out"
    mkfs.vfat --invariant -n CONFIG "$out"
    mcopy -i "$out" ${../haos-dedicated.pub} ::authorized_keys
    mtype -i "$out" ::authorized_keys | cmp ${../haos-dedicated.pub} -
  ''
