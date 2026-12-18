{
  pkgs,
  src,
  k,
}:
let
  inherit (pkgs) lib;
  version = "1.38.0";
  oracle = pkgs.fetchurl {
    url = "https://registry.npmjs.org/karabiner.ts/-/karabiner.ts-${version}.tgz";
    hash = "sha512-ZF9fXZWoHuTbwasBj6LDUy4TP447x+onlWrjp5AMYMdJFXac+u832ut1tlhSDrpoy6n4sQzoOaS+3aytByzPRg==";
  };
  patch = pkgs.writeText "karabiner-test-profile.json" (builtins.toJSON (import ./native.nix k));
in
{
  parity =
    pkgs.runCommandLocal "karabiner-parity"
      {
        nativeBuildInputs = [ pkgs.nodejs ];
        cases = builtins.toJSON (import ./parity.nix { inherit k lib src; });
        passAsFile = [ "cases" ];
      }
      ''
        tar -xzf ${oracle}
        node ${src}/tests/parity.cjs "$PWD/package" "$casesPath" ${version}
        touch "$out"
      '';
  profiles =
    pkgs.runCommandLocal "karabiner-profiles"
      {
        nativeBuildInputs = [
          pkgs.jq
          pkgs.shellcheck
        ];
      }
      ''
        cd ${src}
        shellcheck -s bash modules/activate.sh tests/activation.sh
        bash tests/activation.sh ${patch}
        touch "$out"
      '';
}
