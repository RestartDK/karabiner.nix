k:
let
  options = {
    lazy = true;
    repeat = false;
    hold_down_milliseconds = 200;
    halt = false;
    conditions = [
      {
        type = "variable_if";
        name = "enabled";
        value = true;
      }
    ];
  };
  rejected = value: !(builtins.tryEval (builtins.deepSeq value true)).success;
in
{
  keys = map k.toKey [
    "slash"
    "/"
    0
    9
    "r"
    "r⌘"
    "↖︎"
    "␣"
    "vk_none"
  ];
  modifiedKeys = [
    (k.toKey {
      key = "slash";
      modifiers = "⌘";
      inherit options;
    })
    (k.toKey {
      key = 1;
      modifiers = "⌘⌥";
    })
    (k.toKey {
      key = 1;
      modifiers = {
        left = "⌘";
        right = "⌥";
      };
    })
    (k.toKey {
      key = 1;
      modifiers = [
        "‹⌘"
        "›⌥"
      ];
    })
    (k.toKey {
      key = 1;
      modifiers = "›⌘⇧";
    })
    (k.toKey {
      key = "a";
      options.modifiers = [ "fn" ];
    })
    (k.toKey {
      key = "b";
      modifiers = [ ];
      options.modifiers = [ "fn" ];
    })
    (k.toKey {
      key = "c";
      modifiers = { };
      options.repeat = false;
    })
  ];
  invalidKeys = map (key: rejected (k.toKey key)) [
    "f24"
    "copy"
    "menu"
    "qwerty"
    "l⌘⌥"
  ];
  shortcuts = [
    (k.toHyper { })
    (k.toMeh { })
    (k.toSuperHyper { })
    (k.toNone { })
  ];
  shortcutOptions = [
    (k.toHyper options)
    (k.toMeh options)
    (k.toSuperHyper options)
    (k.toNone options)
  ];
  consumer = map k.toConsumerKey (k.fromAndToConsumerKeyCodes ++ k.toOnlyConsumerKeyCodes);
  buttons = map k.toPointingButton k.pointingButtons;
  desktop = k.toGenericDesktop 129;
  modifiedEvents = [
    (k.toConsumerKey {
      code = "play_or_pause";
      modifiers = "Hyper";
      inherit options;
    })
    (k.toGenericDesktop {
      code = 130;
      modifiers = "l⌘";
      inherit options;
    })
    (k.toPointingButton {
      button = "button3";
      modifiers = [
        "⇧"
        "⌥"
      ];
      inherit options;
    })
  ];
  shell = k."to$" ''echo "Hello world"'';
  apps = map k.toApp [
    "Finder"
    "Visual Studio Code.app"
    ''"Notes"''
    ''"My App.app"''
    "/Applications/Xcode.app"
    "Test.app.app"
    "myapp"
  ];
  paste = k.toPaste "First line\n\"Second\"";
  sounds = k.systemSounds;
  play = map k.toPlaySound (
    k.systemSounds
    ++ [
      "/tmp/my sound.mp3"
      "tink"
    ]
  );
  input = k.toInputSource {
    language = "ja";
    input_source_id = "a";
    input_mode_id = "b";
  };
  variable = [
    (k.toSetVar "x")
    (k.toSetVar {
      name = "x";
      value = 0;
    })
    (k.toSetVar {
      name = "mode";
      value = "normal";
    })
    (k.toSetVar {
      name = "y";
      value = true;
      key_up_value = false;
    })
    (k.toSetVar {
      name = "flag";
      value = false;
      key_up_value = true;
      type = "unset";
    })
    (k.toSetVar {
      name = "z";
      value = 1;
      key_up_value = 2;
      type = "set";
    })
    (k.toUnsetVar "z")
  ];
  expression = [
    (k.toSetVarExpression {
      name = "count";
      expression = "count + 1";
    })
    (k.toSetVarExpression {
      name = "test";
      expression = "x + 1";
      key_up_expression = "x - 1";
    })
  ];
  notification = [
    (k.toNotificationMessage {
      id = "id";
      text = "text";
    })
    (k.toRemoveNotificationMessage "id")
  ];
  mouse = k.toMouseKey {
    x = -1;
    y = 2;
    vertical_wheel = 10;
    horizontal_wheel = -5;
    speed_multiplier = 1.5;
  };
  sticky = [
    (k.toStickyModifier "fn")
    (k.toStickyModifier {
      key = "left_option";
      value = "on";
    })
    (k.toStickyModifier {
      key = "right_control";
      value = "off";
    })
  ];
  doubleClick = k.toCgEventDoubleClick 2;
  cursor = [
    (k.toMouseCursorPosition {
      x = 10;
      y = 20;
    })
    (k.toMouseCursorPosition {
      x = "50%";
      y = "25%";
      screen = 1;
      relative_to = "focused_window";
      fallback_to = "screen";
    })
  ];
  sleep = [
    (k.toSleepSystem null)
    (k.toSleepSystem 0)
    (k.toSleepSystem 300)
  ];
  send = [
    (k.toSendUserCommand "hello")
    (k.toSendUserCommand {
      payload = false;
      endpoint = "";
    })
    (k.toSendUserCommand {
      payload = {
        command = "set_window_frames";
        ids = [
          1
          2
        ];
      };
      endpoint = "/tmp/sock";
    })
    (k.toSendUserCommand {
      payload = {
        endpoint = "inside";
        value = null;
      };
    })
  ];
  replay = k.toFromEvent { };
  sequence = k.toTypeSequence "1!aA>←";
  alphabet = k.toTypeSequence "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890";
  punctuation = k.toTypeSequence "-=[]\\;'`,./!@#$%^&*()\"+:<>?_{|}~";
  symbols = k.toTypeSequence "↑↓←→⇞⇟⏎⎋⌫⌦⇥␣";
  custom = k.toTypeSequence {
    src = "12 Ä\n";
    map = {
      "2" = k.toKey 3;
      " " = k.toKey "spacebar";
      "Ä" = k.toKey {
        key = "q";
        modifiers = "⌥";
      };
      "\n" = k.toKey "⏎";
    };
  };
  empty = k.toTypeSequence "";
  unknown = map (text: rejected (k.toTypeSequence text)) [
    " "
    "\n"
    "x€"
    "⇪"
    "↖︎"
  ];
}
