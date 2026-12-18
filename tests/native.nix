k:
let
  control = k.map {
    from = "a";
    to = "left_control";
  };
  patch = k.mkConfig {
    global.show_in_menu_bar = false;
    devices.external = {
      vendor_id = 1234;
      product_id = 5678;
    };
    defaults = {
      parameters."basic.to_if_alone_timeout_milliseconds" = 180;
      bindings.escape = {
        description = "Escape";
        order = 10;
        manipulators = [
          (k.tapHold {
            from = "caps_lock";
            tap = "escape";
            hold = "left_option";
          })
        ];
        overrides.external = {
          description = "Hyper";
          manipulators = [
            (k.map {
              from = "caps_lock";
              to = k.toHyper { };
            })
          ];
        };
      };
    };
    profiles = {
      Default = {
        settings.virtual_hid_keyboard.keyboard_type_v2 = "ansi";
        bindings.control = {
          order = 20;
          manipulators = [ control ];
          overrides.external.enable = false;
        };
        rules = [
          (k.rule {
            description = "Last";
            manipulators = [
              (k.mapDoubleTap {
                from = "x";
                to = "y";
              })
            ];
          })
        ];
      };
      Games = {
        extends = "Default";
        bindings.control.enable = false;
        parameters."double_tap.delay_milliseconds" = 280;
        simpleModifications = [
          (k.map {
            from = "c";
            to = "b";
          })
        ];
      };
    };
  };
  default = (builtins.head patch.profiles).complex_modifications;
  game = (builtins.elemAt patch.profiles 1).complex_modifications;
  first = r: builtins.head r.manipulators;
  descriptions = p: map (r: r.description) p.rules;
  rejects = v: !(builtins.tryEval (builtins.deepSeq v true)).success;
  invalid = profiles: rejects (k.mkConfig { inherit profiles; });
  row = k.homeRowMods { };
in
assert
  descriptions default == [
    "Hyper"
    "Escape"
    "control"
    "Last"
  ];
assert
  descriptions game == [
    "Hyper"
    "Escape"
    "Last"
  ];
assert game.parameters."basic.to_if_alone_timeout_milliseconds" == 180;
assert
  (builtins.elemAt (builtins.elemAt game.rules 2).manipulators 1)
  .parameters."basic.to_delayed_action_delay_milliseconds" == 280;
assert
  map (r: (builtins.head (first r).conditions).type) (
    builtins.genList (builtins.elemAt default.rules) 3
  ) == [
    "device_if"
    "device_unless"
    "device_unless"
  ];
assert
  (builtins.head (builtins.head row).to_if_held_down).modifiers == [
    "left_option"
    "left_command"
    "left_shift"
  ];
assert
  (builtins.elemAt row 6).to_if_alone == [
    { key_code = "s"; }
    { key_code = "a"; }
  ];
assert invalid {
  A.extends = "B";
  B.extends = "A";
};
assert invalid { A.extends = "missing"; };
assert invalid {
  A.bindings = {
    first.manipulators = [ control ];
    second.manipulators = [ control ];
  };
};
assert invalid {
  A.bindings.first = {
    manipulators = [ control ];
    overrides.missing.enable = false;
  };
};
assert rejects (k.mkConfig { selectedProfile = "missing"; });
assert rejects (
  k.mkConfig {
    devices = {
      a.vendor_id = 1;
      b.vendor_id = 1;
    };
  }
);
assert rejects (
  k.rule {
    description = "Empty";
    manipulators = [ ];
  } { }
);
assert rejects (k.complexModifications { rules = [ ]; });
assert rejects (
  k.writeToProfile {
    name = "missing";
    config.profiles = [ ];
    rules = [ ];
  }
);
assert rejects (
  k.importProfile {
    name = "missing";
    file = ./parity/profiles.json;
  }
);
assert rejects (
  k.homeRowMods {
    left = [
      "a"
      "s"
      "d"
      "d"
    ];
  }
);
patch
