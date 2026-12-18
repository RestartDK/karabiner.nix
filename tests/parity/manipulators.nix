k:
let
  raw = {
    key_code = 33;
    integer_value = 0;
    modifiers.optional = [ "any" ];
  };
  custom = {
    software_function.open_application = {
      frontmost_application_history_index = 1;
      frontmost_application_history_exclusion_bundle_identifiers = [ "^com.apple.finder$" ];
    };
    conditions = [ (k.ifVar "active") ];
    repeat = false;
  };
  rawBasic = {
    type = "basic";
    from = raw;
    to = [ custom ];
  };
  keyMap = {
    "/" = "escape";
    "3" = [
      4
      5
    ];
    "1" = 2;
    a = "⇥";
  };
  cmdB = k.toKey {
    key = "b";
    modifiers = "⌘";
    options.lazy = true;
  };
  tap = args: k.buildManipulators { } (k.mapDoubleTap args);
  rejects = expr: !(builtins.tryEval (builtins.deepSeq expr true)).success;
in
{
  constructorFrom = (k.map { from = raw; }).from;
  constructorBare = k.map { from = raw; };
  constructorTo = k.map {
    from = raw;
    to = [
      custom
      cmdB
    ];
  };
  rawFrom = k.map {
    from = raw;
    to = [
      { key_code = 36; }
      custom
    ];
  };
  rawAny = k.map {
    from.any = "consumer_key_code";
    to = k.toFromEvent { };
  };
  rawSimultaneous = k.map {
    from.simultaneous = [
      { consumer_key_code = 9; }
      { pointing_button = 3; }
    ];
  };
  key = k.map {
    from = "/";
    modifiers = "⌘⌥";
    optionalModifiers = "⌃";
    to = 1;
  };
  sideKey = k.map {
    from = "r⌘";
    to = "‹⌥";
  };
  optionalOnly = k.map {
    from = 1;
    modifiers = "";
    optionalModifiers = "⌘";
    to = 2;
  };
  optionalAliases =
    builtins.map
      (
        modifiers:
        k.map {
          from = 1;
          inherit modifiers;
          to = 2;
        }
      )
      [
        "optionalAny"
        "?any"
        "??"
        "?⌘⌥"
        "?‹⌘⌥"
        "?r⇧"
        { optional = "⌘⌥"; }
      ];
  consumer = k.mapConsumerKey {
    from = "menu";
    modifiers = "⌘⌥";
    optionalModifiers = "⌃";
    to = "spacebar";
  };
  button = k.mapPointingButton {
    from = "button2";
    modifiers = "??";
    to = k.toPointingButton "button3";
  };
  emptyTo = k.map {
    from = "a";
    to = [ ];
    toIfAlone = [ ];
    toIfHeldDown = [ ];
    toAfterKeyUp = [ ];
  };
  modifierActions = k.map {
    from = "a";
    to = [
      (k.toHyper { })
      (k.toMeh { repeat = false; })
      (k.toSuperHyper { })
      (k.toNone { })
    ];
  };
  codeActions = k.map {
    from = "b";
    to = [
      (k.toConsumerKey "rewind")
      (k.toConsumerKey {
        code = "mute";
        modifiers = "⌘";
        options.lazy = true;
      })
      (k.toGenericDesktop {
        code = 129;
        modifiers = "⇧";
        options.repeat = false;
      })
      (k.toPointingButton {
        button = "button3";
        modifiers = "⌘";
        options.lazy = true;
      })
    ];
  };
  shellActions = k.map {
    from = "c";
    to = [
      (k."to$" "date")
      (k.toApp "System Settings.app")
      (k.toPaste "Hello")
      (k.toInputSource { language = "en"; })
    ];
  };
  variableActions = k.map {
    from = "d";
    to = [
      (k.toSetVar { name = "layer"; })
      (k.toSetVar {
        name = "held";
        value = true;
        key_up_value = false;
        type = "set";
      })
      (k.toSetVarExpression {
        name = "count";
        expression = "count + 1";
        key_up_expression = "count - 1";
      })
      (k.toUnsetVar "count")
      (k.toNotificationMessage {
        id = "id";
        text = "text";
      })
      (k.toRemoveNotificationMessage "id")
    ];
  };
  mouseActions = k.map {
    from = "e";
    to = [
      (k.toMouseKey {
        x = 100;
        y = -20;
      })
      (k.toStickyModifier "fn")
      (k.toCgEventDoubleClick 2)
      (k.toMouseCursorPosition {
        x = "30%";
        y = 0;
        relative_to = "current_position";
        fallback_to = "window";
      })
    ];
  };
  softwareActions = k.map {
    from = "f";
    to = [
      (k.toSleepSystem null)
      (k.toSleepSystem 100)
      (k.toSendUserCommand {
        payload = {
          cmd = "open";
          args = [
            1
            false
          ];
        };
        endpoint = "/tmp/sock";
      })
      (k.toFromEvent { })
    ];
  };
  sequence = k.map {
    from = "g";
    to =
      (k.toTypeSequence {
        src = "A! ";
        map." " = k.toKey "spacebar";
      })
      ++ [ "⏎" ];
  };
  timing = k.map {
    from = "h";
    to = "a";
    toIfAlone = [
      custom
      (k.toKey {
        key = 2;
        modifiers = "⌘";
        options.lazy = true;
      })
    ];
    toIfHeldDown = [
      (k.toKey {
        key = "c";
        modifiers = "⌃";
        options.repeat = false;
      })
      3
      custom
    ];
    toAfterKeyUp = [
      (k.toKey {
        key = "d";
        modifiers = "⇧";
        options.halt = true;
      })
      (k.toUnsetVar "held")
    ];
    toDelayedAction = {
      invoked = [
        "a"
        custom
      ];
      canceled = [
        "b"
        "d"
      ];
    };
    description = "timing";
    conditions = [
      (k.ifVar "x")
      (k.ifVar "y")
    ];
    parameters = {
      "basic.simultaneous_threshold_milliseconds" = 3;
      "basic.to_if_alone_timeout_milliseconds" = 2;
    };
  };
  otherPressed = k.map {
    from = "a";
    toIfOtherKeyPressed = [
      {
        otherKeys = [
          {
            key_code = "tab";
            modifiers.optional = [ "any" ];
          }
          { consumer_key_code = "menu"; }
        ];
        to = [
          "left_command"
          custom
        ];
      }
      {
        otherKeys = [ "⎋" ];
        to = cmdB;
      }
    ];
  };
  otherSingle = k.map {
    from = "a";
    toIfOtherKeyPressed = {
      otherKeys = [ { pointing_button = "button4"; } ];
      to = custom;
    };
  };
  chord = k.mapSimultaneous {
    keys = [
      "a"
      "←"
      2
      { any = "pointing_button"; }
    ];
    options = {
      detect_key_down_uninterruptedly = true;
      key_down_order = "strict";
      key_up_order = "strict_inverse";
      key_up_when = "all";
      to_after_key_up = [
        (k.toSetVar {
          name = "released";
          value = true;
        })
      ];
    };
    threshold = 123;
    modifiers = "⌘";
    optionalModifiers = "⌥";
    to = "escape";
    parameters."basic.to_if_alone_timeout_milliseconds" = 200;
  };
  chordBare = k.mapSimultaneous {
    keys = [
      1
      2
    ];
    modifiers = null;
  };
  chordZero = k.mapSimultaneous {
    keys = [
      1
      2
    ];
    options = { };
    threshold = 0;
    modifiers = "?›⌘";
  };
  chordOverride = k.mapSimultaneous {
    keys = [
      "a"
      "s"
    ];
    threshold = 60;
    parameters."basic.simultaneous_threshold_milliseconds" = 85;
  };
  scrollBare = k.mouseMotionToScroll { };
  scrollEmptyModifiers = k.mouseMotionToScroll { modifiers = null; };
  scroll = k.mouseMotionToScroll {
    modifiers = "›⌘⌥";
    optionalModifiers = "⌃";
    conditions = [
      (k.ifVar "a")
      (k.ifVar "b")
    ];
    options = {
      speed_multiplier = 2;
      momentum_scroll_enabled = false;
    };
  };
  scrollOptional = k.mouseMotionToScroll { modifiers = "?›⌥"; };
  defaults = k.defaultDoubleTapParameters;
  doubleTap = tap {
    from = 1;
    to = 2;
  };
  doubleModifier = tap {
    from = "left_shift";
    to = 1;
  };
  doubleDisabled = tap {
    from = "fn";
    singleTap = null;
    delay = 11;
    to = 2;
  };
  doubleRemap = tap {
    from = "left_shift";
    singleTap = 0;
    to = 1;
  };
  doubleSticky = tap {
    from = "a";
    modifiers = "⌘";
    delay = 22;
    to = 2;
    singleTap = k.toKey {
      key = "fn";
      options.lazy = false;
    };
    toIfHeldDown = 5;
  };
  doubleModifiers = tap {
    from = "/";
    modifiers = "‹⌘⌥";
    optionalModifiers = "›⌃⇧";
    delay = 33;
    to = "a";
  };
  doubleAny = tap {
    from = "a";
    modifiers = "any";
    to = "⇥";
  };
  doubleOptional = tap {
    from = 1;
    modifiers = "optionalAny";
    delay = 44;
    to = 2;
  };
  doubleOptionalSide = tap {
    from = 1;
    modifiers = "?>⌘";
    to = 2;
  };
  doubleConditions = tap {
    from = "⇪";
    optionalModifiers = "⌘";
    to = 2;
    description = "tap";
    conditions = [ (k.ifVar "active") ];
    toDelayedAction = {
      invoked = custom;
      canceled = [ ];
    };
    toAfterKeyUp = 3;
    parameters."basic.to_delayed_action_delay_milliseconds" = 345;
  };
  doubleContext = k.buildManipulators { "double_tap.delay_milliseconds" = 314; } [
    (k.mapDoubleTap {
      from = "q";
      to = "escape";
    })
    (k.mapDoubleTap {
      from = "w";
      delay = 110;
      to = "tab";
    })
    (k.mapDoubleTap {
      from = "e";
      delay = 0;
      to = "spacebar";
    })
  ];
  normalize = k.buildManipulators { } [
    rawBasic
    [
      keyMap
      (k.map {
        from = "z";
        to = "x";
      })
    ]
    (k.mapDoubleTap {
      from = "b";
      to = "a";
    })
  ];
  simpleEmpty = k.simpleModifications [ ];
  simple = k.simpleModifications [
    (k.map {
      from = 1;
      to = 2;
    })
    keyMap
    rawBasic
    (k.mapPointingButton {
      from = "button4";
      to = [ ];
    })
  ];
  rejectSimple = builtins.map (m: rejects (k.simpleModifications [ m ])) [
    (k.map { from = 1; })
    (k.map {
      from = 1;
      toIfAlone = 2;
    })
    (k.map {
      from = 1;
      to = 2;
      toIfHeldDown = 3;
    })
    (k.map {
      from = 1;
      to = 2;
      toAfterKeyUp = 3;
    })
    (k.map {
      from = 1;
      to = 2;
      description = "test";
    })
    (k.map {
      from = 1;
      to = 2;
      parameters."basic.to_if_alone_timeout_milliseconds" = 500;
    })
    (k.map {
      from = 1;
      to = 2;
      conditions = [ (k.ifVar "on") ];
    })
    (k.mouseMotionToScroll { })
    (k.mapDoubleTap {
      from = 1;
      to = 2;
    })
    {
      type = "basic";
      from = raw;
      to = null;
    }
  ];
  rejectFrom = builtins.map rejects [
    (k.map { from = "‹⌘⌥"; })
    (k.map { from = "‹x"; })
    (k.map {
      from = 1;
      modifiers = "?⌘⌥x";
    })
    (k.map { from = "vk_none"; })
    (k.mapSimultaneous { keys = [ "" ]; })
    (k.mapSimultaneous { keys = [ "vk_none" ]; })
    (tap { from = "vk_none"; })
    (tap { from = "f21"; })
  ];
}
