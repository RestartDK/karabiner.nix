{ lib, k }:
let
  inherit (lib) optional optionalAttrs optionals;

  defaultLayerParameters = {
    "layer.delay_by_default" = false;
    "layer.delay_milliseconds" = 200;
  };
  defaultDuoLayerParameters = {
    "duo_layer.threshold_milliseconds" = 200;
    "duo_layer.notification" = false;
    "duo_layer.delay_by_default" = false;
    "duo_layer.delay_milliseconds" = 200;
  };
  defaultSimlayerParameters."simlayer.threshold_milliseconds" = 200;

  layerKey =
    kind: key:
    k.getKeyWithAlias {
      inherit key;
      excludeKeys = k.toOnlyKeyCodes ++ k.fromOnlyKeyCodes ++ k.stickyModifierKeyCodes;
      excludeLabel = "as ${kind} key";
    };
  set = name: value: k.toSetVar { inherit name value; };
  sets = name: m: builtins.any (e: e.set_variable.name or null == name) (m.to or [ ]);
  delayParameters = delay: {
    "basic.to_if_held_down_threshold_milliseconds" = delay;
    "basic.to_if_alone_timeout_milliseconds" = delay;
  };

  withLayerModifiers =
    modifiers: members:
    let
      hasModifiers = m: m.mandatory or [ ] != [ ] || m.optional or [ ] != [ ];
      anySide =
        m:
        if m.mandatory or [ ] == [ "any" ] then
          "mandatory"
        else if m.optional or [ ] == [ "any" ] then
          "optional"
        else
          null;
      optionalAny = anySide modifiers == "optional";
      forMember =
        old:
        let
          side = anySide old;
        in
        if side != null then
          { ${side} = [ "any" ]; }
        else if !(hasModifiers old) then
          { ${if optionalAny then "optional" else "mandatory"} = [ "any" ]; }
        else if optionalAny then
          old
        else
          throw "Layers with modifiers cannot have modifiers on manipulators";
    in
    if !(hasModifiers modifiers) then
      members
    else
      map (
        m:
        if m.type != "basic" then
          m
        else
          m
          // {
            from = m.from // {
              modifiers = forMember (m.from.modifiers or { });
            };
          }
      ) members;

  withLeaderMode =
    c: members:
    let
      options = if c.leader == true then { } else c.leader;
      escape =
        options.escape or [
          "escape"
          "caps_lock"
        ];
      escapeKeys =
        if
          builtins.elem escape [
            null
            false
            ""
            0
          ]
        then
          [ ]
        else
          k.asList escape;
      exit =
        m: if m.type != "basic" || k.isSupport m then m else m // { to = (m.to or [ ]) ++ c.deactivate; };
    in
    if c.leader == false then
      members
    else
      (if options.sticky or false then members else map exit members)
      ++ map (
        from:
        k.map {
          inherit from;
          to = c.deactivate;
          conditions = [ c.active ];
        }
      ) escapeKeys;

  configureKey =
    config: m:
    let
      extra = k.map (config // { inherit (m) from; });
      fields = [
        "to"
        "to_if_alone"
        "to_if_held_down"
        "to_after_key_up"
      ];
      appended = builtins.mapAttrs (field: xs: (m.${field} or [ ]) ++ xs) (
        lib.filterAttrs (field: xs: builtins.elem field fields && xs != [ ]) extra
      );
      combined = m // appended;
    in
    if config == null then
      m
    else
      combined
      // optionalAttrs (extra ? to_delayed_action) {
        to_delayed_action = builtins.mapAttrs (
          field: xs: (m.to_delayed_action.${field} or [ ]) ++ xs
        ) extra.to_delayed_action;
      }
      // optionalAttrs (config.replaceToIfAlone or false && combined ? to_if_alone) {
        to_if_alone = builtins.filter (e: e.key_code or null != m.from.key_code) combined.to_if_alone;
      };

  layerTrigger =
    c: key_code:
    let
      inherit (c)
        name
        on
        off
        delay
        modifiers
        ;
      delayed = delay > 0;
      key = { inherit key_code; };
      alone =
        optional (modifiers.mandatory or [ ] == [ ] && c.leader == false) key ++ optional delayed off;
      configure = configureKey (c.args.configKey or null);
      trigger = configure (
        {
          type = "basic";
          from = key // optionalAttrs (modifiers != null) { inherit modifiers; };
          conditions = [
            (
              if delayed then
                k.ifVar {
                  inherit name;
                  value = off.set_variable.value;
                }
              else
                k.unless c.active
            )
            (k.unless (k.ifVar "__layer"))
          ]
          ++ c.conditions;
          to = [
            (if delayed then set name "__delay" else on)
            (set "__layer" 1)
          ]
          ++ optionals (!delayed) c.show;
        }
        // optionalAttrs (alone != [ ]) { to_if_alone = alone; }
        // optionalAttrs (c.leader == false) { to_after_key_up = c.deactivate; }
        // optionalAttrs delayed {
          to_if_held_down = [ on ] ++ c.show;
          to_delayed_action = {
            to_if_invoked = [ ];
            to_if_canceled =
              map
                (
                  event:
                  event
                  // {
                    conditions = [
                      (k.ifVar {
                        inherit name;
                        value = "__delay";
                      })
                    ];
                  }
                )
                (
                  [
                    key
                    off
                  ]
                  ++ c.clear
                );
          };
          parameters = delayParameters delay // {
            "basic.to_delayed_action_delay_milliseconds" = delay;
          };
        }
      );
    in
    {
      id = builtins.toJSON [
        "layer"
        key_code
        modifiers
        c.conditionKeys
      ];
      items = [ trigger ];
      reusable = trigger ? to_after_key_up;
      merge =
        m:
        configure (
          m
          // optionalAttrs (!(sets name m)) {
            to = m.to ++ [ on ];
            to_after_key_up = m.to_after_key_up ++ [ off ];
          }
        );
    };

  duoTrigger =
    c:
    let
      inherit (c) keys delay args;
      delayed = delay > 0;
      activate = [ c.on ] ++ k.events (args.toIfActivated or [ ]) ++ c.show;
      options =
        (args.options or { })
        // {
          to_after_key_up =
            (args.options.to_after_key_up or [ ]) ++ optionals (c.leader == false) c.deactivate;
        }
        // optionalAttrs delayed { key_down_order = "strict"; };
      trigger =
        order:
        k.mapSimultaneous (
          {
            keys = order;
            inherit options;
            inherit (c) threshold;
            modifiers = "??";
            conditions = [ (k.unless c.active) ] ++ c.conditions;
          }
          // (
            if delayed then
              {
                toIfHeldDown = activate;
                toIfAlone = map k.toKey order;
                parameters = delayParameters delay;
              }
            else
              { to = activate; }
          )
        );
      merge =
        m:
        let
          opts = m.from.simultaneous_options;
          # Both delayed key orders share one release list upstream. Each appends to it.
          release =
            opts.to_after_key_up
            ++ (
              if m ? to then
                [ c.off ]
              else
                [
                  c.off
                  c.off
                ]
            );
        in
        if sets c.name m then
          m
        else
          m
          // {
            from = m.from // {
              simultaneous_options = opts // {
                to_after_key_up = release;
              };
            };
          }
          // optionalAttrs (m ? to) { to = m.to ++ [ c.on ]; };
    in
    {
      id = builtins.toJSON [
        "duo_layer"
        (builtins.sort builtins.lessThan (map toString keys))
        c.conditionKeys
      ];
      items = [ (trigger keys) ] ++ optional delayed (trigger (lib.reverseList keys));
      reusable = true;
      inherit merge;
    };

  sharedKeys =
    c:
    let
      add =
        seen: key:
        if builtins.elem key c.keys then
          throw "Key ${key} is already used in ${c.description}"
        else if builtins.elem key seen then
          throw "Key ${key} is already used as shared layer key in  ${c.description}"
        else
          seen ++ [ key ];
    in
    builtins.foldl' add [ ] (map (layerKey "layer") (k.asList (c.args.enableLayer or [ ])));

  simlayerMembers =
    c: members:
    let
      inherit (c) args modifiers;
      options = {
        detect_key_down_uninterruptedly = true;
        key_down_order = "strict";
        key_up_order = "strict_inverse";
        key_up_when = "any";
      }
      // (args.options or { })
      // {
        to_after_key_up = (args.options.to_after_key_up or [ ]) ++ c.deactivate;
      };
      member =
        m:
        if m.type != "basic" then
          throw "Unsupported manipulator type ${m.type} in simlayer ${c.description}"
        else if m.from.key_code or "" == "" then
          throw "Missing from.key_code in simlayer ${c.description}"
        else if modifiers == null then
          m
        else
          m
          // {
            # Explicit modifiers replace both sides; the implicit optional-any only overrides optional.
            from = m.from // {
              modifiers =
                if args ? modifiers || args ? optionalModifiers then
                  modifiers
                else
                  (m.from.modifiers or { }) // modifiers;
            };
          };
      activated = k.events (args.toIfActivated or [ ]);
      simultaneous =
        m: key:
        {
          type = "basic";
          parameters."basic.simultaneous_threshold_milliseconds" = c.threshold;
          to = [ c.on ] ++ (m.to or [ ]) ++ activated;
          from = {
            simultaneous = [
              { key_code = key; }
              { inherit (m.from) key_code; }
            ];
            simultaneous_options = options;
          }
          // optionalAttrs (modifiers != null) { inherit modifiers; };
        }
        // optionalAttrs (c.conditions != [ ]) { inherit (c) conditions; };
      base = map member members;
    in
    if members == [ ] then
      throw ''"manipulators" is empty in "${c.description}"''
    else
      base ++ builtins.concatMap (m: map (simultaneous m) c.keys) base;

  prepare =
    parameters: args:
    let
      kind = args._layer;
      duo = kind == "duo_layer";
      sim = kind == "simlayer";
      keys =
        if !duo then
          map (layerKey kind) (k.asList args.key)
        else if builtins.length args.keys == 2 then
          args.keys
        else
          throw "duoLayer requires two keys";
      prefix = if duo then "duo-layer" else kind;
      provided = args.varName or "";
      name =
        if provided != "" then provided else "${prefix}-${lib.concatMapStringsSep "-" toString keys}";
      description =
        args.description or (
          if duo then
            "DuoLayer " + (if provided != "" then name else lib.concatMapStringsSep " " toString keys)
          else if sim then
            "Simlayer - ${name}"
          else
            "Layer - ${name}"
        );
      conditions = map k.buildCondition (k.asList (args.conditions or [ ]));
      value = args.onValue or 1;
      active = k.ifVar { inherit name value; };
      off = set name (args.offValue or 0);
      notification = args.notification or (if duo then parameters."duo_layer.notification" else false);
      text = if notification == true then description else notification;
      id = "${prefix}-${name}";
      notify = notification != false && notification != "";
      # A single-key toggle checks the resolved message, not just the option.
      showMessage = notify && (duo || text != "");
      removeMessage = k.toRemoveNotificationMessage id;
      delayPrefix = if duo then kind else "layer";
      delay = args.delay or parameters."${delayPrefix}.delay_by_default";
      c = {
        inherit
          args
          keys
          name
          description
          conditions
          active
          off
          ;
        on = set name value;
        conditionKeys = builtins.sort builtins.lessThan (map builtins.toJSON conditions);
        modifiers =
          if sim && !(args ? modifiers || args ? optionalModifiers) then
            { optional = [ "any" ]; }
          else
            k.fromModifiers (args.modifiers or null) (args.optionalModifiers or null);
        leader = args.leaderMode or false;
        threshold =
          if args.threshold or 0 != 0 then args.threshold else parameters."${kind}.threshold_milliseconds";
        delay =
          if delay == true then
            parameters."${delayPrefix}.delay_milliseconds"
          else if delay == false then
            0
          else
            delay;
        show = optional showMessage (k.toNotificationMessage { inherit id text; });
        clear = optional showMessage removeMessage;
        deactivate = [
          off
        ]
        ++ (if duo || sim then k.events (args.toIfDeactivated or [ ]) else [ (set "__layer" 0) ])
        ++ (if c.leader == false then c.clear else optional notify removeMessage);
      };
      members = k.applyConditions ([ active ] ++ conditions) (
        k.buildManipulators parameters (args.manipulators or [ ])
      );
      normal = withLeaderMode c members;
    in
    {
      rule = {
        inherit description;
        manipulators =
          if sim then
            simlayerMembers c members
          else if duo then
            normal
          else
            withLayerModifiers c.modifiers normal;
      };
      triggers =
        if duo then
          [ (duoTrigger c) ]
        else
          map (layerTrigger (
            if sim then
              c
              // {
                deactivate = [
                  off
                  (set "__layer" 0)
                ];
              }
            else
              c
          )) (if sim then sharedKeys c else keys);
    };

  # Keep the first reusable trigger at its original position, folding later additions
  # into it. A leader without release actions cannot own a shared layer trigger.
  buildLayers =
    parameters: rules:
    let
      params =
        defaultLayerParameters // defaultDuoLayerParameters // defaultSimlayerParameters // parameters;
      compile =
        i: rule:
        if !(rule ? _layer) then
          {
            inherit rule;
            triggers = [ ];
          }
        else
          let
            built = prepare params rule;
          in
          {
            inherit (built) rule;
            triggers = lib.imap0 (
              j: t:
              t
              // {
                position = [
                  i
                  j
                ];
              }
            ) built.triggers;
          };
      compiled = lib.imap0 compile rules;
      groups = builtins.groupBy (t: t.id) (builtins.concatMap (r: r.triggers) compiled);
      combine =
        owner: next:
        if owner == null then
          (if next.reusable then next else null)
        else
          owner // { items = map next.merge owner.items; };
      owners = builtins.mapAttrs (_: builtins.foldl' combine null) groups;
      resolve =
        t:
        let
          owner = owners.${t.id};
        in
        if owner == null || t.position < owner.position then
          t.items
        else if t.position == owner.position then
          owner.items
        else
          [ ];
      render =
        { rule, triggers }:
        if triggers == [ ] then
          rule
        else
          rule
          // {
            manipulators = builtins.concatMap resolve (lib.reverseList triggers) ++ rule.manipulators;
          };
    in
    map render compiled;

  layer = args: args // { _layer = "layer"; };
in
{
  inherit
    defaultLayerParameters
    defaultDuoLayerParameters
    defaultSimlayerParameters
    layer
    buildLayers
    ;
  modifierLayer = args@{ modifiers, ... }: layer args;
  hyperLayer = args: layer ({ modifiers = "Hyper"; } // args);
  duoLayer = args: args // { _layer = "duo_layer"; };
  simlayer = args: args // { _layer = "simlayer"; };
}
