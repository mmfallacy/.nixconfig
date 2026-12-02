{
  pkgs ? import <nixpkgs> { },
  extraPkgs ? [ ],
}:
pkgs.mkShellNoCC {
  name = "default";
  buildInputs =
    with pkgs;
    [
      nh
      age
      just
      python3
      rsync
    ]
    ++ extraPkgs;
}
