{ lib, k }:
let
  numbered =
    prefix: first: last:
    map (i: prefix + toString i) (lib.range first last);

  codes = rec {
    stickyModifierKeyCodes = [
      "left_control"
      "left_shift"
      "left_option"
      "left_command"
      "right_control"
      "right_shift"
      "right_option"
      "right_command"
      "fn"
    ];
    modifierKeyCodes = stickyModifierKeyCodes ++ [ "caps_lock" ];
    controlOrSymbolKeyCodes = [
      "return_or_enter"
      "escape"
      "delete_or_backspace"
      "delete_forward"
      "tab"
      "spacebar"
      "hyphen"
      "equal_sign"
      "open_bracket"
      "close_bracket"
      "backslash"
      "non_us_pound"
      "semicolon"
      "quote"
      "grave_accent_and_tilde"
      "comma"
      "period"
      "slash"
      "non_us_backslash"
    ];
    arrowKeyCodes = [
      "up_arrow"
      "down_arrow"
      "left_arrow"
      "right_arrow"
      "page_up"
      "page_down"
      "home"
      "end"
    ];
    letterKeyCodes = lib.stringToCharacters "abcdefghijklmnopqrstuvwxyz";
    numberKeyCodes = lib.stringToCharacters "1234567890";
    functionKeyCodes = numbered "f" 1 20;
    keypadKeyCodes = [
      "keypad_num_lock"
      "keypad_slash"
      "keypad_asterisk"
      "keypad_hyphen"
      "keypad_plus"
      "keypad_enter"
    ]
    ++ map (n: "keypad_${n}") numberKeyCodes
    ++ [
      "keypad_period"
      "keypad_equal_sign"
      "keypad_comma"
    ];
    pcKeyboardKeyCodes = [
      "print_screen"
      "scroll_lock"
      "pause"
      "insert"
      "application"
      "help"
      "power"
    ];
    internationalKeyCodes = [
      "international1"
      "international3"
      "lang1"
      "lang2"
    ];
    japaneseKeyCodes = [
      "japanese_eisuu"
      "japanese_kana"
    ];
    otherKeyCodes = [
      "volume_down"
      "volume_up"
      "mute"
      "volume_decrement"
      "volume_increment"
    ];
    fromOnlyKeyCodes =
      numbered "f" 21 24
      ++ [
        "execute"
        "menu"
        "select"
        "stop"
        "again"
        "undo"
        "cut"
        "copy"
        "paste"
        "find"
        "international2"
      ]
      ++ numbered "international" 4 9
      ++ numbered "lang" 3 9
      ++ [
        "japanese_pc_nfer"
        "japanese_pc_xfer"
        "japanese_pc_katakana"
        "keypad_equal_sign_as400"
        "locking_caps_lock"
        "locking_num_lock"
        "locking_scroll_lock"
        "alternate_erase"
        "sys_req_or_attention"
        "cancel"
        "clear"
        "prior"
        "return"
        "separator"
        "out"
        "oper"
        "clear_or_again"
        "cr_sel_or_props"
        "ex_sel"
      ];
    toOnlyKeyCodes = [
      "vk_none"
      "vk_consumer_brightness_down"
      "vk_consumer_brightness_up"
      "vk_mission_control"
      "vk_launchpad"
      "vk_dashboard"
      "vk_consumer_illumination_down"
      "vk_consumer_illumination_up"
      "vk_consumer_previous"
      "vk_consumer_play"
      "vk_consumer_next"
      "display_brightness_decrement"
      "display_brightness_increment"
      "rewind"
      "play_or_pause"
      "fastforward"
      "apple_display_brightness_decrement"
      "apple_display_brightness_increment"
      "dashboard"
      "launchpad"
      "mission_control"
      "apple_top_case_display_brightness_decrement"
      "apple_top_case_display_brightness_increment"
      "illumination_decrement"
      "illumination_increment"
    ];
  };

  validKeys = lib.genAttrs (lib.concatLists (builtins.attrValues codes)) (_: true);

  modifierKeyAliases = {
    "⌘" = "command";
    "⌥" = "option";
    "⌃" = "control";
    "⇧" = "shift";
    "⇪" = "caps_lock";
  };
  arrowKeyAliases = {
    "↑" = "up_arrow";
    "↓" = "down_arrow";
    "←" = "left_arrow";
    "→" = "right_arrow";
    "⇞" = "page_up";
    "⇟" = "page_down";
    "↖︎" = "home";
    "↘︎" = "end";
  };
  controlOrSymbolKeyAliases = {
    "⏎" = "return_or_enter";
    "⎋" = "escape";
    "⌫" = "delete_or_backspace";
    "⌦" = "delete_forward";
    "⇥" = "tab";
    "␣" = "spacebar";
    "-" = "hyphen";
    "=" = "equal_sign";
    "[" = "open_bracket";
    "]" = "close_bracket";
    "\\" = "backslash";
    ";" = "semicolon";
    "'" = "quote";
    "`" = "grave_accent_and_tilde";
    "," = "comma";
    "." = "period";
    "/" = "slash";
  };
  keyAliases = arrowKeyAliases // controlOrSymbolKeyAliases // { "⇪" = "caps_lock"; };

  namedMultiModifierAliases = rec {
    Meh = [
      "option"
      "control"
      "shift"
    ];
    Hyper = [ "command" ] ++ Meh;
    SuperHyper = Hyper ++ [ "fn" ];
  };
  multiModifierAliases = namedMultiModifierAliases // {
    "⌘⇧" = [
      "command"
      "shift"
    ];
    "⌥⇧" = [
      "option"
      "shift"
    ];
    "⌃⇧" = [
      "control"
      "shift"
    ];
    "⌘⌥" = [
      "command"
      "option"
    ];
    "⌘⌃" = [
      "command"
      "control"
    ];
    "⌥⌃" = [
      "option"
      "control"
    ];
    "⌘⌥⌃" = [
      "command"
      "option"
      "control"
    ];
    "⌘⌥⇧" = [
      "command"
      "option"
      "shift"
    ];
    "⌘⌃⇧" = [
      "command"
      "control"
      "shift"
    ];
    "⌥⌃⇧" = namedMultiModifierAliases.Meh;
    "⌘⌥⌃⇧" = namedMultiModifierAliases.Hyper;
  };

  absent = x: x == null || x == "";
  sidePrefix = "(left|l|<|‹|right|r|>|›)";
  matchSide = builtins.match "${sidePrefix}((⌘|⌥|⌃|⇧)*)";
  isSideMultiModifierAlias = src: matchSide src != null;

  sided =
    side: src:
    let
      modifiers = parseModifierParam src;
      prefix =
        m:
        if
          builtins.elem m [
            "command"
            "option"
            "control"
            "shift"
          ]
        then
          "${side}_${m}"
        else
          m;
    in
    if modifiers == null then null else map prefix modifiers;

  parseSide =
    matched:
    let
      side =
        if
          builtins.elem (builtins.head matched) [
            "left"
            "l"
            "<"
            "‹"
          ]
        then
          "left"
        else
          "right";
    in
    if matched == null then null else sided side (builtins.elemAt matched 1);

  orEmpty = xs: if xs == null then [ ] else xs;
  parseModifierParam =
    src:
    if absent src then
      null
    else if builtins.isString src then
      let
        matched = matchSide src;
      in
      if matched != null then
        parseSide matched
      else
        multiModifierAliases.${src} or [ (modifierKeyAliases.${src} or src) ]
    else if builtins.isList src then
      # An array containing a side alias expands each element as a full modifier parameter.
      if builtins.any isSideMultiModifierAlias src then
        builtins.concatMap (m: orEmpty (parseModifierParam m)) src
      else
        map (m: modifierKeyAliases.${m} or m) src
    else
      let
        left = sided "left" (src.left or src.l or null);
        right = sided "right" (src.right or src.r or null);
        modifiers = orEmpty left ++ orEmpty right;
      in
      if modifiers == [ ] then null else modifiers;

  parseFromModifierParams =
    mandatory: optional:
    if absent mandatory && absent optional then
      null
    else
      lib.filterAttrs (_: v: v != null) {
        mandatory = parseModifierParam mandatory;
        optional = parseModifierParam optional;
      };

  fromModifiers =
    mandatory: optional:
    if
      builtins.elem mandatory [
        "optionalAny"
        "?any"
        "??"
      ]
    then
      parseFromModifierParams null "any"
    else if builtins.isString mandatory && lib.hasPrefix "?" mandatory then
      if builtins.match "[?]${sidePrefix}?(⌘|⌥|⌃|⇧|⇪)*" mandatory == null then
        throw "${mandatory} is not valid optional alias"
      else
        parseFromModifierParams null (parseModifierParam (lib.removePrefix "?" mandatory))
    else if builtins.isAttrs mandatory && mandatory ? optional then
      parseFromModifierParams null mandatory.optional
    else
      parseFromModifierParams mandatory optional;

  getKeyWithAlias =
    arg:
    let
      key = if builtins.isAttrs arg then arg.key else arg;
      matched = matchSide key;
      modifiers = parseSide matched;
    in
    if builtins.isInt key then
      toString key
    else if keyAliases ? ${key} then
      keyAliases.${key}
    else if validKeys ? ${key} then
      if builtins.elem key (arg.excludeKeys or [ ]) then
        throw "Key ${key} cannot be used ${arg.excludeLabel or "here"}"
      else
        key
    else if matched != null then
      if modifiers != null && builtins.length modifiers == 1 then
        builtins.head modifiers
      else
        throw "Invalid key ${key}"
    else
      throw "${key} is not valid key_code";
in
codes
// {
  inherit
    modifierKeyAliases
    arrowKeyAliases
    controlOrSymbolKeyAliases
    namedMultiModifierAliases
    multiModifierAliases
    isSideMultiModifierAlias
    parseModifierParam
    parseFromModifierParams
    fromModifiers
    getKeyWithAlias
    ;
  parseSideMultiModifierAlias = src: parseSide (matchSide src);

  pointingButtons = numbered "button" 1 32;
  fromAndToConsumerKeyCodes = [
    "rewind"
    "play_or_pause"
    "fast_forward"
    "mute"
    "volume_decrement"
    "volume_increment"
    "al_terminal_lock_or_screensaver"
    "eject"
    "scan_previous_track"
    "scan_next_track"
    "al_word_processor"
    "al_text_editor"
    "al_spreadsheet"
    "al_presentation_app"
    "al_email_reader"
    "al_calculator"
    "al_local_machine_browser"
    "al_internet_browser"
    "al_dictionary"
    "fastforward"
  ];
  fromOnlyConsumerKeyCodes = [
    "menu"
    "stop"
    "microphone"
    "selection"
    "bass_boost"
    "loudness"
    "bass_increment"
    "bass_decrement"
    "al_graphics_editor"
    "al_database_app"
    "al_newsreader"
    "al_voicemail"
    "al_contacts_or_address_book"
    "al_Calendar_Or_Schedule"
    "al_task_or_project_manager"
    "al_log_or_journal_or_timecard"
    "al_checkbook_or_finance"
    "al_a_or_v_capture_or_playback"
    "al_lan_or_wan_browser"
    "al_remote_networking_or_isp_connect"
    "al_network_conference"
    "al_network_chat"
    "al_telephony_or_dialer"
    "al_logon"
    "al_logoff"
    "al_logon_or_logoff"
    "al_control_panel"
    "al_command_line_processor_or_run"
    "al_process_or_task_manager"
    "al_select_task_or_application"
    "al_next_task_or_application"
    "al_previous_task_or_application"
    "al_preemptive_halt_task_or_application"
    "al_integrated_help_center"
    "al_documents"
    "al_thesaurus"
    "al_desktop"
    "al_spell_check"
    "al_grammer_check"
    "al_wireless_status"
    "al_keyboard_layout"
    "al_virus_protection"
    "al_encryption"
    "al_screen_saver"
    "al_alarms"
    "al_clock"
    "al_file_browser"
    "al_power_status"
    "al_image_browser"
    "al_audio_browser"
    "al_movie_browser"
    "al_digital_rights_manager"
    "al_digital_wallet"
    "al_instant_messaging"
    "al_oem_feature_browser"
    "al_oem_help"
    "al_online_community"
    "al_entertainment_content_browser"
    "al_online_shopping_browswer"
    "al_smart_card_information_or_help"
    "al_market_monitor_or_finance_browser"
    "al_customized_corporate_news_browser"
    "al_online_activity_browswer"
    "al_research_or_search_browswer"
    "al_audio_player"
    "al_message_status"
    "al_contact_sync"
    "al_navigation"
    "al_contextaware_desktop_assistant"
    "ac_home"
    "ac_back"
    "ac_forward"
    "ac_refresh"
    "ac_bookmarks"
    "ac_search"
    "ac_zoom_out"
    "ac_zoom_in"
    "menu_pick"
    "menu_up"
    "menu_down"
    "menu_left"
    "menu_right"
    "menu_escape"
    "menu_value_increase"
    "menu_value_decrease"
    "data_on_screen"
    "closed_caption"
    "closed_caption_select"
    "vcr_or_tv"
    "broadcast_mode"
    "snapshot"
    "still"
    "picture_in_picture_toggle"
    "picture_in_picture_swap"
    "red_menu_button"
    "green_menu_button"
    "blue_menu_button"
    "yellow_menu_button"
    "aspect"
    "three_dimensional_mode_select"
  ];
  toOnlyConsumerKeyCodes = [
    "display_brightness_decrement"
    "display_brightness_increment"
    "dictation"
  ];
}
