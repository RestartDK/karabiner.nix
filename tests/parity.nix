{
  k,
  lib,
  src,
}:
let
  files = builtins.attrNames (builtins.readDir ./parity);
  suites = map (lib.removeSuffix ".nix") (builtins.filter (lib.hasSuffix ".nix") files);
in
lib.genAttrs suites (
  topic: lib.toFunction (import (./parity + "/${topic}.nix") k) "${src}/tests/parity"
)
