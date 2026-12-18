{ lib, k }:
let
  event =
    param: field: convert: arg:
    let
      value = if builtins.isAttrs arg then arg.${param} else arg;
      modifiers = k.parseModifierParam (arg.modifiers or null);
    in
    removeAttrs (arg.options or { }) [ "modifiers" ]
    // {
      ${field} = convert value;
    }
    // lib.optionalAttrs (modifiers != null) { inherit modifiers; };

  toKey = event "key" "key_code" (
    key:
    k.getKeyWithAlias {
      inherit key;
      excludeKeys = k.fromOnlyKeyCodes;
      excludeLabel = "as to.key_code";
    }
  );

  shell = shell_command: { inherit shell_command; };
  systemSounds = [
    "Tink"
    "Submarine"
    "Sosumi"
    "Morse"
    "Ping"
    "Pop"
    "Purr"
    "Glass"
    "Hero"
    "Frog"
    "Funk"
    "Blow"
    "Bottle"
    "Basso"
  ];

  shifted = lib.genAttrs (map lib.toUpper k.letterKeyCodes) lib.toLower // {
    "!" = "1";
    "@" = "2";
    "#" = "3";
    "$" = "4";
    "%" = "5";
    "^" = "6";
    "&" = "7";
    "*" = "8";
    "(" = "9";
    ")" = "0";
    "\"" = "'";
    "+" = "=";
    ":" = ";";
    "<" = ",";
    ">" = ".";
    "?" = "/";
    "_" = "-";
    "{" = "[";
    "|" = "\\";
    "}" = "]";
    "~" = "`";
  };
  sequenceMap =
    lib.genAttrs (
      k.numberKeyCodes
      ++ k.letterKeyCodes
      ++ builtins.attrNames k.arrowKeyAliases
      ++ builtins.attrNames k.controlOrSymbolKeyAliases
    ) toKey
    // builtins.mapAttrs (
      _: key:
      toKey {
        inherit key;
        modifiers = "⇧";
      }
    ) shifted;

  # Nix splits strings into bytes. Keep each UTF-8 lead byte with its continuation bytes (80..BF).
  continuation = "${builtins.substring 1 1 "À"}-${builtins.substring 1 1 "ÿ"}";
  characters =
    src: builtins.filter builtins.isList (builtins.split "([^${continuation}][${continuation}]*)" src);
in
{
  inherit toKey systemSounds;
  toHyper =
    options:
    toKey {
      key = "left_command";
      modifiers = "⌥⌃⇧";
      inherit options;
    };
  toMeh =
    options:
    toKey {
      key = "left_option";
      modifiers = "⌃⇧";
      inherit options;
    };
  toSuperHyper =
    options:
    toKey {
      key = "fn";
      modifiers = "⌘⌥⌃⇧";
      inherit options;
    };
  toNone =
    options:
    toKey {
      key = "vk_none";
      inherit options;
    };
  toConsumerKey = event "code" "consumer_key_code" lib.id;
  toGenericDesktop = event "code" "generic_desktop" lib.id;
  toPointingButton = event "button" "pointing_button" lib.id;

  "to$" = shell;
  toApp =
    app:
    let
      unquoted = lib.removeSuffix "\"" (lib.removePrefix "\"" app);
      matched = builtins.match "(.*).app" unquoted;
      name = if matched == null then unquoted else builtins.head matched;
    in
    shell ''open -a "${if name == "" then app else name}".app'';
  toPaste =
    text:
    shell (
      ''
        osascript -e '
        set prev to the clipboard
        set the clipboard to "${text}"
        tell application "System Events"
          keystroke "v" using command down
          delay 0.1
        end tell
        set the clipboard to prev''
      + "'"
    );
  toPlaySound =
    sound:
    let
      file = if builtins.elem sound systemSounds then "/System/Library/Sounds/${sound}.aiff" else sound;
    in
    shell "afplay ${file}";

  toInputSource = select_input_source: { inherit select_input_source; };
  toSetVar = arg: {
    set_variable = {
      value = 1;
    }
    // (if builtins.isAttrs arg then arg else { name = arg; });
  };
  toSetVarExpression = set_variable: { inherit set_variable; };
  toUnsetVar = name: {
    set_variable = {
      inherit name;
      type = "unset";
    };
  };
  toNotificationMessage = set_notification_message: { inherit set_notification_message; };
  toRemoveNotificationMessage =
    id:
    k.toNotificationMessage {
      inherit id;
      text = "";
    };
  toMouseKey = mouse_key: { inherit mouse_key; };
  toStickyModifier =
    arg:
    let
      key = if builtins.isAttrs arg then arg.key else arg;
    in
    {
      sticky_modifier.${key} = arg.value or "toggle";
    };
  toCgEventDoubleClick = button: { software_function.cg_event_double_click = { inherit button; }; };
  toMouseCursorPosition = position: { software_function.set_mouse_cursor_position = position; };
  toSleepSystem = delay: {
    software_function.iokit_power_management_sleep_system = lib.optionalAttrs (delay != null) {
      delay_milliseconds = delay;
    };
  };
  toSendUserCommand =
    arg:
    let
      endpoint = arg.endpoint or "";
    in
    {
      send_user_command = {
        payload = arg.payload or arg;
      }
      // lib.optionalAttrs (endpoint != null && endpoint != "") { inherit endpoint; };
    };
  toFromEvent = _: { from_event = true; };

  toTypeSequence =
    arg:
    let
      src = if builtins.isAttrs arg then arg.src else arg;
      custom = arg.map or { };
      lookup =
        match:
        let
          c = builtins.head match;
        in
        custom.${c} or sequenceMap.${c}
          or (throw "${c} is unknown. Please provide a map with { ${c}: {ToEvent} }");
    in
    map lookup (characters src);
}
