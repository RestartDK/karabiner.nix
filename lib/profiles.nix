{ lib, k }:
let
  # Reject identical, shadowed shortcuts in named groups. Raw rules remain
  # available for intentional priority chains, including layer support keys.
  validate =
    profile: rules:
    let
      entries = lib.concatMap (
        r:
        map (m: {
          name = builtins.toJSON {
            inherit (m) from;
            conditions = m.conditions or [ ];
          };
          value = r.description;
        }) (builtins.filter (m: m.type == "basic") r.manipulators)
      ) rules;
      conflicts = lib.filterAttrs (_: descriptions: builtins.length descriptions > 1) (
        lib.zipAttrs (map (e: { ${e.name} = e.value; }) entries)
      );
      first = builtins.head (builtins.attrValues conflicts);
    in
    if conflicts == { } then
      rules
    else
      throw "Profile '${profile}': conflicting bindings: ${lib.concatStringsSep ", " first}";

  compileBindings =
    devices: parameters: bindings:
    let
      device = name: devices.${name} or (throw "Undefined Karabiner device '${name}'");
      sorted = lib.sort (a: b: a.order < b.order) (
        lib.mapAttrsToList (id: spec: {
          inherit id spec;
          order = spec.order or 100;
        }) bindings
      );
      expand =
        { id, spec, ... }:
        let
          base = removeAttrs spec [
            "order"
            "overrides"
          ];
          overrides = spec.overrides or { };
          ids = map device (builtins.attrNames overrides);
          render =
            extra:
            {
              enable ? true,
              description ? id,
              manipulators ? [ ],
              conditions ? [ ],
            }:
            lib.optional enable (
              k.rule {
                inherit description manipulators;
                conditions = conditions ++ extra;
              } parameters
            );
          override = name: changes: render [ (k.ifDevice (device name)) ] (base // changes);
        in
        builtins.deepSeq ids (
          lib.concatLists (lib.mapAttrsToList override overrides)
          ++ render (lib.optional (ids != [ ]) (k.unless (k.ifDevice ids))) base
        );
    in
    lib.concatMap expand sorted;

  compile =
    devices: name:
    {
      bindings ? { },
      rules ? [ ],
      parameters ? { },
      settings ? { },
      simpleModifications ? null,
    }:
    let
      named = validate name (compileBindings devices parameters bindings);
      allRules = named ++ rules;
      reserved = builtins.intersectAttrs settings {
        name = null;
        selected = null;
        simple_modifications = null;
        complex_modifications = null;
      };
    in
    if reserved != { } then
      throw "Reserved profile settings: ${lib.concatStringsSep ", " (builtins.attrNames reserved)}"
    else
      settings
      // {
        inherit name;
      }
      // lib.optionalAttrs (allRules != [ ] || parameters != { }) {
        complex_modifications = k.complexModifications {
          inherit parameters;
          rules = allRules;
        };
      }
      // lib.optionalAttrs (simpleModifications != null) {
        simple_modifications = k.simpleModifications simpleModifications;
      };
in
{
  # The result is a patch, not a replacement for Karabiner's mutable config.
  mkConfig =
    {
      profiles ? { },
      devices ? { },
      defaults ? { },
      global ? { },
      selectedProfile ? null,
    }:
    let
      resolve =
        path: name:
        let
          p = profiles.${name} or (throw "Unknown parent profile '${name}'");
          base = if p.extends or null == null then defaults else resolve (path ++ [ name ]) p.extends;
        in
        if builtins.elem name path then
          throw "Profile cycle: ${lib.concatStringsSep " -> " (path ++ [ name ])}"
        else
          (lib.recursiveUpdate base (removeAttrs p [ "extends" ]))
          // {
            rules = (base.rules or [ ]) ++ (p.rules or [ ]);
          };
      make = name: _: compile devices name (resolve [ ] name);
      identifiers = builtins.attrValues devices;
    in
    if selectedProfile != null && !builtins.hasAttr selectedProfile profiles then
      throw "Unknown selected profile '${selectedProfile}'"
    else if
      builtins.any (d: !builtins.isAttrs d || d == { }) identifiers
      || lib.unique identifiers != identifiers
    then
      throw "Device identifiers must be non-empty, distinct attribute sets"
    else
      {
        inherit global selectedProfile;
        profiles = lib.mapAttrsToList make profiles;
      };
}
