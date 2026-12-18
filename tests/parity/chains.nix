k:
let
  binding = k.map {
    from = "k";
    modifiers = "optionalAny";
    to = [
      (k.toKey {
        key = "b";
        modifiers = "⌘";
        options.repeat = false;
      })
      (k.toHyper { })
      (k.toMeh { })
      (k.toSuperHyper { })
      (k.toNone { })
      (k.toConsumerKey "mute")
      (k.toGenericDesktop {
        code = 12;
        modifiers = "⌘";
      })
      (k.toPointingButton "button3")
      (k."to$" "date")
      (k.toApp "Finder")
      (k.toPaste "hello")
      (k.toInputSource { language = "ja"; })
      (k.toSetVar {
        name = "layer";
        value = 1;
        key_up_value = 0;
      })
      (k.toSetVarExpression {
        name = "count";
        expression = "count + 1";
      })
      (k.toUnsetVar "count")
      (k.toNotificationMessage {
        id = "hint";
        text = "Ready";
      })
      (k.toRemoveNotificationMessage "hint")
      (k.toMouseKey { x = 1; })
      (k.toStickyModifier "left_shift")
      (k.toCgEventDoubleClick 0)
      (k.toMouseCursorPosition {
        x = 0;
        y = 0;
      })
      (k.toSleepSystem 1000)
      (k.toSendUserCommand { payload.id = "stop"; })
      (k.toFromEvent { })
      (k.toTypeSequence "Aa!")
    ];
    toIfAlone = [
      "a"
      "b"
    ];
    toIfHeldDown = k.toKey {
      key = "c";
      modifiers = "r⌘";
    };
    toAfterKeyUp = "d";
    toDelayedAction = {
      invoked = k.toSetVar "delayed";
      canceled = k.toUnsetVar "delayed";
    };
    toIfOtherKeyPressed = {
      otherKeys = [ { key_code = "f"; } ];
      to = "x";
    };
  };
in
{
  chained = [ binding ];
  inherit (binding) from;
}
