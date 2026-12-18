{ k, lib }:
{
  # The pure equivalents of file updates: evaluate with no config for a dry run,
  # or pass a config read with lib.importJSON. Activation handles live files.
  writeToGlobal = config: global: config // { global = (config.global or { }) // global; };
  writeToProfile =
    {
      name,
      config ? {
        profiles = [ { inherit name; } ];
      },
      rules,
      parameters ? { },
      simpleModifications ? null,
    }:
    let
      matches = p: p.name == name;
      update =
        p:
        if !matches p then
          p
        else
          p
          // {
            complex_modifications = k.complexModifications { inherit rules parameters; };
          }
          // lib.optionalAttrs (simpleModifications != null) {
            simple_modifications = k.simpleModifications simpleModifications;
          };
    in
    if !builtins.any matches config.profiles then
      throw "Profile '${name}' not found"
    else
      config // { profiles = map update config.profiles; };
}
