{ lib, k }:
let
  inherit (lib) optional optionalAttrs;

  fromModifiers =
    args:
    let
      modifiers = k.fromModifiers (args.modifiers or null) (args.optionalModifiers or null);
    in
    optionalAttrs (modifiers != null) { inherit modifiers; };

  fromKey =
    excludeLabel: key:
    if builtins.isAttrs key then
      key
    else
      {
        key_code = k.getKeyWithAlias {
          inherit key excludeLabel;
          excludeKeys = k.toOnlyKeyCodes;
        };
      };

  conditions =
    args:
    optionalAttrs (args ? conditions) {
      conditions = k.asList args.conditions;
    };

  otherKeyPressed = entry: {
    other_keys = builtins.map (fromKey "for other_keys") entry.otherKeys;
    to = k.events entry.to;
  };

  basic =
    args: from:
    {
      type = "basic";
      inherit from;
    }
    // conditions args
    // optionalAttrs (args ? description) { inherit (args) description; }
    // optionalAttrs (args ? parameters) { inherit (args) parameters; }
    // optionalAttrs (args ? to) { to = k.events args.to; }
    // optionalAttrs (args ? toIfAlone) { to_if_alone = k.events args.toIfAlone; }
    // optionalAttrs (args ? toIfHeldDown) { to_if_held_down = k.events args.toIfHeldDown; }
    // optionalAttrs (args ? toAfterKeyUp) { to_after_key_up = k.events args.toAfterKeyUp; }
    // optionalAttrs (args ? toDelayedAction) {
      to_delayed_action = {
        to_if_invoked = k.events args.toDelayedAction.invoked;
        to_if_canceled = k.events args.toDelayedAction.canceled;
      };
    }
    // optionalAttrs (args ? toIfOtherKeyPressed) {
      to_if_other_key_pressed = builtins.map otherKeyPressed (k.asList args.toIfOtherKeyPressed);
    };

  defaultDoubleTapParameters."double_tap.delay_milliseconds" = 200;

  doubleTap =
    args: parameters:
    let
      key = k.getKeyWithAlias {
        key = args.from;
        excludeKeys = k.fromOnlyKeyCodes ++ k.toOnlyKeyCodes;
        excludeLabel = "for double tap";
      };
      from = {
        key_code = key;
      }
      // fromModifiers args;
      base = basic args from;
      mandatory = from.modifiers.mandatory or [ ];
      name = lib.concatStringsSep "-" (
        [
          "double-tap"
          key
        ]
        ++ optional (mandatory != [ ]) (lib.concatStringsSep "," mandatory)
        ++ optional (from.modifiers.optional or [ ] != [ ]) (
          lib.concatStringsSep "," from.modifiers.optional
        )
      );
      active = k.ifVar name;
      reset = k.toSetVar {
        inherit name;
        value = 0;
      };
      delay =
        if args.delay or 0 != 0 then
          args.delay
        else
          parameters."double_tap.delay_milliseconds"
            or defaultDoubleTapParameters."double_tap.delay_milliseconds";

      single =
        if !(args ? singleTap) then
          {
            key_code = key;
          }
          // optionalAttrs (from ? modifiers.mandatory) {
            modifiers = builtins.filter (modifier: modifier != "any") mandatory;
          }
        else if args.singleTap == null || builtins.isAttrs args.singleTap then
          args.singleTap
        else
          k.toKey args.singleTap;
      sticky = single != null && builtins.elem (single.key_code or null) k.stickyModifierKeyCodes;
    in
    [
      # The second tap only checks the latch, even under a conditional rule.
      (k.supportManipulator (base // { conditions = [ active ]; }))
      (
        base
        // {
          to = [
            (k.toSetVar {
              inherit name;
              value = 1;
            })
          ]
          ++ optional sticky (single // { lazy = single.lazy or true; });
          conditions = (base.conditions or [ ]) ++ [ (k.unless active) ];
          to_delayed_action = {
            to_if_invoked = optional (single != null) single ++ [ reset ];
            to_if_canceled = [ reset ];
          };
          parameters = {
            "basic.to_if_held_down_threshold_milliseconds" = delay;
            "basic.to_delayed_action_delay_milliseconds" = delay;
          }
          // (base.parameters or { });
        }
        // optionalAttrs (sticky && base.to_if_held_down or [ ] == [ ]) {
          to_if_held_down = [ single ];
        }
      )
    ];

  simple =
    manipulator:
    let
      extra = builtins.attrNames (
        removeAttrs manipulator [
          "type"
          "from"
          "to"
        ]
      );
    in
    if manipulator.type != "basic" || !(manipulator ? from && manipulator ? to) then
      throw "simple_modifications manipulator isn't a BasicManipulator"
    else if manipulator.from == null || manipulator.to == null then
      throw "simple_modifications manipulator missing to/from"
    else if extra != [ ] then
      throw "simple_modifications manipulator contains unsupported fields: ${lib.concatStringsSep ", " extra}. Only 'from' and 'to' are allowed."
    else
      { inherit (manipulator) from to; };
in
{
  inherit defaultDoubleTapParameters;
  mapDoubleTap = doubleTap;

  map =
    args:
    basic args (
      if builtins.isAttrs args.from then
        args.from
      else
        fromKey "for from.key_code" args.from // fromModifiers args
    );

  mapConsumerKey = args: basic args ({ consumer_key_code = args.from; } // fromModifiers args);
  mapPointingButton = args: basic args ({ pointing_button = args.from; } // fromModifiers args);

  mapSimultaneous =
    args:
    let
      from = {
        simultaneous = builtins.map (fromKey "for from.simultaneous") args.keys;
      }
      // fromModifiers args
      // optionalAttrs (args ? options) {
        simultaneous_options = args.options;
      };
    in
    basic (
      args
      // optionalAttrs (args.threshold or 0 != 0) {
        parameters = {
          "basic.simultaneous_threshold_milliseconds" = args.threshold;
        }
        // (args.parameters or { });
      }
    ) from;

  mouseMotionToScroll =
    args:
    {
      type = "mouse_motion_to_scroll";
    }
    // conditions args
    // optionalAttrs (args ? modifiers || args ? optionalModifiers) { from = fromModifiers args; }
    // optionalAttrs (args ? options) { inherit (args) options; };

  buildManipulators =
    parameters: source:
    if builtins.isList source then
      builtins.concatMap (k.buildManipulators parameters) source
    else if builtins.isFunction source then
      source parameters
    else if source ? type then
      [ source ]
    else
      let
        # Like Object.entries, enumerate digit keys before symbol keys.
        keys = builtins.partition (key: builtins.elem key k.numberKeyCodes) (builtins.attrNames source);
      in
      builtins.map (
        from:
        k.map {
          inherit from;
          to = source.${from};
        }
      ) (keys.right ++ keys.wrong);

  simpleModifications = source: builtins.map simple (k.buildManipulators { } source);
}
