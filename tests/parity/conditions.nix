k:
let
  custom = k.ConditionBuilder {
    type = "variable_if";
    name = "typing";
    value = true;
  };
  devices = [
    { vendor_id = 123; }
    {
      product_id = 45;
      is_keyboard = true;
    }
  ];
  cases = [
    (k.ifVar "layer")
    (k.ifVar {
      name = "mode";
      value = "insert";
      description = "text";
    })
    (k.ifApp "^com\\.example")
    (k.ifApp {
      bundle_identifiers = [
        "foo"
        "bar"
      ];
      file_paths = [ "bin\\.app$" ];
    })
    (k.ifDevice (builtins.head devices))
    (k.ifDeviceExists {
      identifiers = devices;
      description = "plugged in";
    })
    (k.ifKeyboardType [
      "iso"
      "ansi"
    ])
    (k.ifInputSource { language = "ja"; })
    (k.ifEventChanged { })
    (k.ifEventChanged false)
    (k.ifExpression "system.now.milliseconds < timeout")
    custom
  ];
in
{
  accessibility = k.accessibilityVariable;
  builder = [
    (k.isConditionBuilder custom)
    (k.isConditionBuilder (k.buildCondition custom))
  ];
  positive = map k.buildCondition cases;
  negative = map k.unless cases;
  twice = map (c: k.unless (k.unless c)) cases;
  raw = k.buildCondition (k.buildCondition custom);
}
