{
  k,
  lib,
  topics ? [ ],
  src ? toString ../.,
}:
let
  files = builtins.attrNames (builtins.readDir ./parity);
  suites = map (lib.removeSuffix ".nix") (builtins.filter (lib.hasSuffix ".nix") files);
in
lib.genAttrs (if topics == [ ] then suites else topics) (
  topic: lib.toFunction (import (./parity + "/${topic}.nix") k) "${src}/tests/parity"
)
