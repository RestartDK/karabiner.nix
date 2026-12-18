k:
let
  codes = {
    inherit (k)
      stickyModifierKeyCodes
      modifierKeyCodes
      controlOrSymbolKeyCodes
      arrowKeyCodes
      letterKeyCodes
      numberKeyCodes
      functionKeyCodes
      keypadKeyCodes
      pcKeyboardKeyCodes
      internationalKeyCodes
      japaneseKeyCodes
      otherKeyCodes
      fromOnlyKeyCodes
      toOnlyKeyCodes
      ;
  };
  sideAliases = [
    "left⌘"
    "l⌘⇧"
    "<⌥"
    "‹⌃"
    "right⌥"
    "r⌃"
    ">⇧"
    "›⌘⌥⌃⇧"
    "r"
    "left"
    "⌘"
    "Hyper"
    "l⇪"
    "right_option"
  ];
  rejected = value: !(builtins.tryEval (builtins.deepSeq value true)).success;
in
codes
// {
  inherit (k)
    pointingButtons
    fromAndToConsumerKeyCodes
    fromOnlyConsumerKeyCodes
    toOnlyConsumerKeyCodes
    modifierKeyAliases
    arrowKeyAliases
    controlOrSymbolKeyAliases
    namedMultiModifierAliases
    multiModifierAliases
    ;
  allKeys = map k.getKeyWithAlias (builtins.concatLists (builtins.attrValues codes));
  keyAliases = map k.getKeyWithAlias (
    builtins.attrNames k.arrowKeyAliases
    ++ builtins.attrNames k.controlOrSymbolKeyAliases
    ++ [
      "⇪"
      0
      9
      "l"
      "r"
      "r⌘"
      "‹⌃"
      "left⇧"
      ">⌥"
    ]
  );
  exclusions = [
    (k.getKeyWithAlias {
      key = "→";
      excludeKeys = [ "right_arrow" ];
    })
    (k.getKeyWithAlias {
      key = 1;
      excludeKeys = [ "1" ];
    })
    (k.getKeyWithAlias {
      key = "r⌘";
      excludeKeys = [ "right_command" ];
    })
    (k.getKeyWithAlias {
      key = "escape";
      excludeKeys = k.toOnlyKeyCodes;
    })
  ];
  invalidKeys = map (key: rejected (k.getKeyWithAlias key)) [
    ""
    "⇧"
    "unknown"
    "‹⌘⌥"
    "‹x"
    "button2"
    "menu_pick"
  ];
  excluded = rejected (
    k.getKeyWithAlias {
      key = "vk_none";
      excludeKeys = k.toOnlyKeyCodes;
    }
  );
  sideDetection = map k.isSideMultiModifierAlias sideAliases;
  sideParsing = map k.parseSideMultiModifierAlias sideAliases;
  aliases = map k.parseModifierParam (
    builtins.attrNames k.modifierKeyAliases ++ builtins.attrNames k.multiModifierAliases
  );
  empty = [
    (k.parseModifierParam null)
    (k.parseModifierParam "")
    (k.parseModifierParam { })
    (k.parseModifierParam [ ])
    (k.parseFromModifierParams null null)
    (k.parseFromModifierParams { } null)
    (k.parseFromModifierParams "l" null)
  ];
  arrays = map k.parseModifierParam [
    [
      "right_command"
      "⌥"
    ]
    [
      "l⌘"
      "⌥"
      "l"
      ""
    ]
    [
      "‹⌘"
      "›⌥⌃"
    ]
    [
      "r⇧"
      "Hyper"
      "⌘⌃"
    ]
    [
      "fn"
      "⇪"
      "⌘"
      "⌘"
    ]
  ];
  sides = map k.parseModifierParam [
    { left = "⌥"; }
    {
      left = "⌥";
      right = "⌃⇧";
    }
    {
      l = "⌘";
      r = "⌥⌃";
    }
    {
      left = "SuperHyper";
      right = [
        "fn"
        "⇪"
        "right_option"
        "⌘"
      ];
    }
    { left = "win"; }
    {
      left = "r⌘";
      l = "⌃";
      right.l = "⇧";
    }
  ];
  fromParams = [
    (k.parseFromModifierParams "⌘" null)
    (k.parseFromModifierParams null { right = "⌥"; })
    (k.parseFromModifierParams "left_option" [
      "right_command"
      "right_shift"
    ])
    (k.parseFromModifierParams "l⌘" [
      "‹⌘"
      "›⌥⌃"
    ])
    (k.parseFromModifierParams "any" "any")
  ];
  overloads = map (value: k.fromModifiers value null) [
    null
    ""
    "any"
    "optionalAny"
    "?any"
    "??"
    "?⌘⌥"
    "?‹⌘⌥"
    "?r⇧"
    "?⇪"
    "?"
    { optional = "any"; }
    { optional = "⌘⌥"; }
    { optional.left = "Meh"; }
  ];
  twoArguments = [
    (k.fromModifiers "⌘⌥" "⌃")
    (k.fromModifiers "" "⌘")
    (k.fromModifiers null "any")
    (k.fromModifiers "?⌘" "any")
  ];
  invalidOptional = map (m: rejected (k.fromModifiers m null)) [
    "?⌘⌥x"
    "?Hyper"
    "?shift"
  ];
}
