k:
let
  build = layer: builtins.head (k.buildLayers { } [ layer ]);
  rejects = layer: !(builtins.tryEval (builtins.deepSeq (build layer) true)).success;
  binding = k.map {
    from = "h";
    to = "←";
  };
  bind = builder: args: builder (args // { manipulators = [ binding ]; });
  layer = bind k.layer;
  duo = bind k.duoLayer;
  sim = bind k.simlayer;
  complex = rules: k.complexModifications { inherit rules; };
  condition = k.unless (k.ifVar "ready");
  app = k.ifApp "app";
  custom = k.ConditionBuilder {
    type = "variable_if";
    name = "custom";
    value = true;
  };
  ab = [
    "a"
    "b"
  ];
  ba = [
    "b"
    "a"
  ];
in
{
  defaults = [
    k.defaultLayerParameters
    k.defaultDuoLayerParameters
    k.defaultSimlayerParameters
  ];
  emptyLayer = build (
    k.layer {
      key = "a";
      varName = "";
    }
  );
  multipleKeys = build (
    k.layer {
      key = [
        "⇪"
        4
        "␣"
      ];
      manipulators."1" = k.toKey 2;
    }
  );
  conditions = build (
    k.layer {
      key = "a";
      varName = "mode";
      onValue = 2;
      offValue = -1;
      conditions = [
        custom
        condition
      ];
      manipulators = [
        (k.map {
          from = "h";
          to = "←";
          conditions = [ (k.ifEventChanged { }) ];
        })
      ];
    }
  );
  blankDescription = [
    (build (
      k.layer {
        key = "a";
        description = "";
        notification = true;
        delay = true;
      }
    ))
    (build (layer {
      key = "b";
      description = "";
      leaderMode = true;
      delay = true;
      notification = true;
    }))
    (build (
      k.duoLayer {
        keys = [
          "c"
          "d"
        ];
        description = "";
        notification = true;
      }
    ))
  ];
  notification = build (
    k.layer {
      key = "a";
      description = "Navigate";
      notification = true;
    }
  );
  hyper = build (
    bind k.hyperLayer {
      key = "a";
      varName = "hyper";
      onValue = "on";
      offValue = "off";
    }
  );
  modifier = build (
    k.modifierLayer {
      key = "b";
      modifiers = "‹⌘";
      manipulators = [
        (k.map {
          from = "f";
          modifiers = { };
          to = "q";
        })
        (k.map {
          from = "g";
          modifiers = "any";
          optionalModifiers = "⇧";
          to = "r";
        })
        (k.map {
          from = "i";
          modifiers = "??";
          to = "s";
        })
        (k.mouseMotionToScroll { modifiers = "⌥"; })
      ];
    }
  );
  optionalModifier = build (layer {
    key = "c";
    optionalModifiers = "›⌥";
  });
  optionalAny = build (
    k.layer {
      key = "d";
      modifiers = "??";
      manipulators = [
        binding
        (k.map {
          from = 1;
          modifiers = "r⌘";
          to = 2;
        })
        (k.map {
          from = 3;
          modifiers = "any";
          to = 4;
        })
        (k.map {
          from = 5;
          modifiers = "⇧";
          optionalModifiers = "any";
          to = 6;
        })
      ];
    }
  );
  configure = build (
    k.layer {
      key = "⇪";
      configKey = {
        to = "b";
        toIfAlone = k.toKey {
          key = "c";
          modifiers = "⌘";
        };
        toIfHeldDown = "d";
        toAfterKeyUp = "e";
        toDelayedAction = {
          invoked = "f";
          canceled = "g";
        };
        replaceToIfAlone = true;
      };
    }
  );
  replaceAll = build (
    k.layer {
      key = "x";
      configKey = {
        toIfAlone = k.toKey {
          key = "x";
          modifiers = "⌥";
        };
        replaceToIfAlone = true;
      };
    }
  );
  leader = build (
    k.layer {
      key = "a";
      leaderMode = true;
      notification = true;
      manipulators = [
        (k.map {
          from = 1;
          to = 2;
        })
        (k.map { from = 3; })
        (k.mouseMotionToScroll { })
        (k.mapDoubleTap {
          from = 4;
          to = 5;
          singleTap = k.toKey 6;
        })
      ];
    }
  );
  sticky = build (layer {
    key = "b";
    modifiers = "??";
    conditions = [ app ];
    notification = "Stay";
    leaderMode = {
      sticky = true;
      escape = [
        "␣"
        { pointing_button = "button2"; }
      ];
    };
  });
  noEscape = build (layer {
    key = "c";
    leaderMode.escape = [ ];
  });
  delay = build (
    k.layer {
      key = "a";
      delay = true;
      notification = true;
    }
  );
  delayedLeader = build (
    bind k.hyperLayer {
      key = "d";
      varName = "slow";
      onValue = true;
      offValue = false;
      delay = 125;
      notification = "Slow";
      leaderMode.escape = "⇪";
      configKey = {
        toIfHeldDown = "h";
        toDelayedAction = {
          invoked = "g";
          canceled = "f";
        };
      };
    }
  );
  shared = complex [
    (layer {
      key = "a";
      varName = "one";
      notification = true;
    })
    (k.rule {
      description = "plain";
      manipulators = [ binding ];
    })
    (layer {
      key = ab;
      varName = "two";
      onValue = 2;
      offValue = -2;
      configKey = {
        to = "k";
        toAfterKeyUp = "l";
      };
    })
    (layer {
      key = "a";
      varName = "one";
      configKey = {
        toIfAlone = "q";
        replaceToIfAlone = true;
      };
    })
    (layer {
      key = "a";
      varName = "three";
      conditions = [
        condition
        app
      ];
    })
    (layer {
      key = "a";
      varName = "four";
      conditions = [
        app
        condition
      ];
    })
    (layer {
      key = "a";
      varName = "five";
      modifiers = "??";
    })
    (sim {
      key = "x";
      varName = "six";
      enableLayer = ab;
    })
    (sim {
      key = "y";
      varName = "seven";
      modifiers = null;
      enableLayer = "a";
    })
  ];
  sharedLeader = complex [
    (layer {
      key = "a";
      varName = "first";
      leaderMode = true;
    })
    (layer {
      key = "a";
      varName = "second";
      leaderMode = true;
    })
    (layer {
      key = "a";
      varName = "third";
      leaderMode = true;
      configKey.toAfterKeyUp = "f";
    })
    (layer {
      key = "a";
      varName = "fourth";
    })
    (layer {
      key = "a";
      varName = "last";
      leaderMode = true;
    })
  ];
  duplicateKeys = complex [
    (layer {
      key = [
        "a"
        "b"
        "a"
      ];
      configKey.to = "x";
    })
    (layer {
      key = "b";
      varName = "other";
    })
  ];
  sharedDelay = complex [
    (layer {
      key = "a";
      varName = "one";
      delay = true;
      configKey.toDelayedAction = {
        invoked = "d";
        canceled = [ ];
      };
    })
    (layer {
      key = "a";
      varName = "two";
      configKey.toDelayedAction = {
        invoked = "e";
        canceled = "f";
      };
    })
  ];
  duo = build (duo {
    keys = [
      1
      2
    ];
  });
  duoAliases = build (
    k.duoLayer {
      keys = [
        "⇪"
        "␣"
      ];
      notification = true;
    }
  );
  duoOptions = build (
    k.duoLayer {
      keys = ab;
      varName = "duo";
      onValue = 2;
      offValue = -1;
      description = "Two";
      threshold = 150;
      options = {
        key_up_order = "strict_inverse";
        to_after_key_up = [ (k.toKey "x") ];
      };
      conditions = [
        condition
        custom
      ];
      toIfActivated = [
        "y"
        (k.toSetVar { name = "extra"; })
      ];
      toIfDeactivated = "z";
      notification = true;
    }
  );
  duoLeader = build (duo {
    keys = ab;
    leaderMode = true;
    notification = "Two";
    toIfDeactivated = "c";
  });
  duoSticky = build (duo {
    keys = ab;
    options.to_after_key_up = [ (k.toKey "c") ];
    leaderMode = {
      sticky = true;
      escape = {
        key_code = "q";
        modifiers.mandatory = [ "command" ];
      };
    };
  });
  duoDelay = build (
    k.duoLayer {
      keys = [
        "x"
        "y"
      ];
      delay = true;
      notification = "Hold";
      options.key_down_order = "insensitive";
    }
  );
  duoDelayedLeader = build (duo {
    keys = [
      "k"
      "j"
    ];
    delay = 160;
    threshold = 80;
    toIfActivated = 1;
    leaderMode.escape = "⇪";
    notification = true;
  });
  duoSharing = complex [
    (duo {
      keys = ab;
      varName = "first";
    })
    (duo {
      keys = ba;
      varName = "first";
    })
    (duo {
      keys = ba;
      varName = "second";
      delay = true;
      notification = true;
    })
    (duo {
      keys = ab;
      varName = "third";
      conditions = [
        app
        condition
      ];
    })
    (duo {
      keys = ba;
      varName = "last";
      conditions = [
        condition
        app
      ];
    })
  ];
  duoDelayedSharing = complex [
    (duo {
      keys = ab;
      varName = "first";
      delay = true;
    })
    (duo {
      keys = ba;
      varName = "second";
    })
    (duo {
      keys = ba;
      varName = "first";
    })
  ];
  sim = build (
    k.simlayer {
      key = "b";
      varName = "mode";
      threshold = 95;
      onValue = true;
      offValue = false;
      manipulators = [
        binding
        (k.map { from = "j"; })
      ];
    }
  );
  simKeys = build (
    k.simlayer {
      key = [
        "⇪"
        "a"
        2
      ];
      conditions = [ custom ];
      enableLayer = [
        "␣"
        "b"
      ];
      manipulators = [
        (k.map {
          from = "h";
          to = "←";
          conditions = [ condition ];
        })
        (k.map {
          from = "c";
          modifiers = "r⌘";
          to = "d";
        })
      ];
    }
  );
  simOptions = build (sim {
    key = "a";
    description = "New";
    modifiers = "›⌘";
    optionalModifiers = "⇧";
    options = {
      key_up_when = "all";
      detect_key_down_uninterruptedly = false;
      to_after_key_up = [ (k.toKey "x") ];
    };
    toIfActivated = [
      "y"
      (k.toSetVar { name = "test"; })
    ];
    toIfDeactivated = "z";
  });
  simNoModifiers = build (
    k.simlayer {
      key = "a";
      modifiers = null;
      enableLayer = "z";
      manipulators = [
        (k.map {
          from = "c";
          modifiers = "⌥";
          to = "d";
        })
      ];
    }
  );
  simExplicitOptional = build (
    k.simlayer {
      key = "a";
      modifiers.optional = "⇪";
      manipulators = [
        (k.map {
          from = "c";
          modifiers = "⌥";
          to = "d";
        })
      ];
    }
  );
  simDoubleTap = build (
    k.simlayer {
      key = "a";
      manipulators = [
        (k.mapDoubleTap {
          from = "c";
          to = "d";
        })
      ];
    }
  );
  globalParameters = k.complexModifications {
    rules = [
      (k.layer {
        key = "a";
        manipulators = [
          (k.mapDoubleTap {
            from = "x";
            to = "y";
          })
        ];
      })
      (k.layer {
        key = "b";
        delay = false;
      })
      (k.layer {
        key = "c";
        delay = 0;
      })
      (k.layer {
        key = "d";
        delay = 90;
      })
      (sim {
        key = "e";
        enableLayer = "f";
      })
      (sim {
        key = "g";
        varName = "sim";
        threshold = 75;
      })
      (k.duoLayer {
        keys = [
          "h"
          "i"
        ];
      })
      (k.duoLayer {
        keys = [
          "j"
          "k"
        ];
        notification = false;
        delay = false;
        threshold = 110;
      })
      (k.duoLayer {
        keys = [
          "l"
          "m"
        ];
        notification = true;
        delay = 80;
      })
    ];
    parameters = {
      "double_tap.delay_milliseconds" = 131;
      "layer.delay_by_default" = true;
      "layer.delay_milliseconds" = 115;
      "simlayer.threshold_milliseconds" = 101;
      "duo_layer.threshold_milliseconds" = 102;
      "duo_layer.notification" = "Default";
      "duo_layer.delay_by_default" = true;
      "duo_layer.delay_milliseconds" = 103;
    };
  };
  invalidLayerKey = rejects (k.layer { key = "left_shift"; });
  invalidSimKey = rejects (sim {
    key = "f21";
  });
  invalidSharedKey = rejects (sim {
    key = "a";
    enableLayer = "vk_none";
  });
  conflictingModifiers = rejects (
    k.layer {
      key = "a";
      modifiers = "⌘";
      manipulators = [
        (k.map {
          from = 1;
          modifiers = "⌥";
        })
      ];
    }
  );
  conflictingOptional = rejects (
    k.hyperLayer {
      key = "a";
      manipulators = [
        (k.map {
          from = 1;
          modifiers = "?⌥";
        })
      ];
    }
  );
  conflictingSimKey = rejects (sim {
    key = "⇪";
    enableLayer = "caps_lock";
  });
  repeatedSharedKey = rejects (sim {
    key = "a";
    enableLayer = [
      "b"
      "c"
      "b"
    ];
  });
  emptySim = rejects (k.simlayer { key = "a"; });
  unsupportedSimMember = rejects (
    k.simlayer {
      key = "a";
      manipulators = [ (k.mouseMotionToScroll { }) ];
    }
  );
  missingSimKey = rejects (
    k.simlayer {
      key = "a";
      manipulators = [ (k.mapConsumerKey { from = "mute"; }) ];
    }
  );
}
