{ lib, k }:
let
  supportSuffix = "__support__manipulator";
  conditionally =
    skipSupport: conditions: manipulators:
    let
      cs = map k.buildCondition (k.asList conditions);
    in
    if cs == [ ] then
      manipulators
    else
      map (
        m:
        if m.type != "basic" || (skipSupport && k.isSupport m) then
          m
        else
          m // { conditions = (m.conditions or [ ]) ++ cs; }
      ) manipulators;
  imported =
    description: rules:
    if builtins.isList rules then
      {
        inherit description;
        manipulators = lib.concatMap (rule: rule.manipulators) rules;
      }
    else
      throw "${description}: expected a rules array";
in
{
  asList = lib.toList;
  events =
    xs:
    lib.concatMap (
      x: if builtins.isList x then k.events x else [ (if builtins.isAttrs x then x else k.toKey x) ]
    ) (k.asList xs);
  isSupport = m: lib.hasSuffix supportSuffix (m.description or "");
  supportManipulator = m: m // { description = (m.description or "") + supportSuffix; };
  applyConditions = conditionally true;
  withCondition = conditions: source: conditionally false conditions (k.buildManipulators { } source);
  withMapper =
    source: mapper:
    k.buildManipulators { } (
      if builtins.isList source then
        lib.imap0 (i: v: mapper v i) source
      else
        lib.mapAttrsToList mapper source
    );
  withModifier =
    mods: source: parameters:
    let
      shared =
        if builtins.isAttrs mods && mods ? mandatory then
          k.fromModifiers mods.mandatory (mods.optional or null)
        else
          k.fromModifiers mods null;
      add =
        m:
        let
          old = m.from.modifiers or { };
          extras = lib.mapAttrs (
            name: values:
            let
              all = (old.${name} or [ ]) ++ values;
            in
            if builtins.elem "any" all then [ "any" ] else lib.unique all
          ) shared;
        in
        m
        // {
          from = (m.from or { }) // {
            modifiers = old // extras;
          };
        };
    in
    map add (k.buildManipulators parameters source);
  rule =
    {
      description,
      manipulators,
      conditions ? [ ],
    }:
    parameters:
    let
      ms = k.buildManipulators parameters manipulators;
    in
    if ms == [ ] then
      throw "Empty manipulators in rule '${description}'"
    else
      {
        inherit description;
        manipulators = k.applyConditions conditions ms;
      };
  defaultComplexModificationsParameters = {
    "basic.to_if_alone_timeout_milliseconds" = 1000;
    "basic.to_if_held_down_threshold_milliseconds" = 500;
    "basic.to_delayed_action_delay_milliseconds" = 500;
    "basic.simultaneous_threshold_milliseconds" = 50;
    "mouse_motion_to_scroll.speed" = 100;
  };
  complexModifications =
    {
      rules,
      parameters ? { },
    }:
    let
      rendered = map (r: if builtins.isFunction r then r parameters else r) rules;
      expanded =
        if builtins.any (r: r ? _layer) rendered then k.buildLayers parameters rendered else rendered;
      nonempty = builtins.filter (r: r.manipulators != [ ]) expanded;
      internal = builtins.attrNames (
        k.defaultDoubleTapParameters
        // k.defaultLayerParameters
        // k.defaultSimlayerParameters
        // k.defaultDuoLayerParameters
      );
    in
    if nonempty == [ ] then
      throw "complex_modifications requires at least one non-empty rule"
    else
      {
        rules = nonempty;
        parameters = k.defaultComplexModificationsParameters // removeAttrs parameters internal;
      };
  importJson = file: imported "Imported from ${toString file}" (lib.importJSON file).rules;
  importProfile =
    { name, file }:
    let
      profile = lib.findFirst (
        p: p.name == name
      ) (throw "Profile '${name}' not found") (lib.importJSON file).profiles;
    in
    imported "Imported from profile ${name}" profile.complex_modifications.rules;
}
