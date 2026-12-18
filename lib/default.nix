{ lib }:
let
  k = lib.foldl' (acc: part: acc // (import part { inherit k lib; })) { } [
    ./keys.nix
    ./events.nix
    ./conditions.nix
    ./manipulators.nix
    ./rules.nix
    ./output.nix
    ./layers.nix
    ./profiles.nix
    ./presets.nix
  ];
in
k
