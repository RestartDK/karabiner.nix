{
  pkgs,
  src,
  k,
}:
let
  inherit (pkgs) lib;
  pinned = (lib.importJSON ../package-lock.json).packages."node_modules/karabiner.ts";
  oracle = pkgs.fetchurl {
    url = pinned.resolved;
    hash = pinned.integrity;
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
        mkdir -p node_modules/karabiner.ts
        tar -xzf ${oracle} --strip-components=1 -C node_modules/karabiner.ts
        NODE_PATH="$PWD/node_modules" KARABINER_RESULTS="$casesPath" node ${src}/tests/parity.cjs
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
