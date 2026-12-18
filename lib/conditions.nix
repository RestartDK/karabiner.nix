{ k, lib }:
let
  many =
    type: field: value:
    if builtins.isAttrs value && value ? ${field} then
      { inherit type; } // value
    else
      {
        inherit type;
        "${field}" = k.asList value;
      };
  accessibility = key: "accessibility.focused_ui_element.${key}";
in
{
  # Native constructors return JSON directly. The explicit wrapper also accepts
  # custom conditions, without embedding builder metadata in generated rules.
  ConditionBuilder = condition: { _condition = condition; };
  isConditionBuilder = v: v ? _condition;
  buildCondition = v: v._condition or v;
  unless =
    source:
    let
      c = k.buildCondition source;
    in
    c
    // {
      type =
        if lib.hasSuffix "_if" c.type then
          lib.removeSuffix "_if" c.type + "_unless"
        else if lib.hasSuffix "_unless" c.type then
          lib.removeSuffix "_unless" c.type + "_if"
        else
          throw "Not a Karabiner condition: ${c.type}";
    };
  ifVar =
    v:
    {
      type = "variable_if";
      value = 1;
    }
    // (if builtins.isAttrs v then v else { name = v; });
  ifApp =
    v:
    {
      type = "frontmost_application_if";
    }
    // (if builtins.isAttrs v then v else { bundle_identifiers = k.asList v; });
  ifDevice = many "device_if" "identifiers";
  ifDeviceExists = many "device_exists_if" "identifiers";
  ifKeyboardType = many "keyboard_type_if" "keyboard_types";
  ifInputSource = many "input_source_if" "input_sources";
  ifEventChanged =
    v:
    {
      type = "event_changed_if";
      value = true;
    }
    // (if builtins.isAttrs v then v else { value = v; });
  ifExpression =
    v: { type = "expression_if"; } // (if builtins.isAttrs v then v else { expression = v; });
  accessibilityVariable = {
    roleString = accessibility "role_string";
    subroleString = accessibility "subrole_string";
    titleString = accessibility "title_string";
    windowPositionX = accessibility "window_position_x";
    windowPositionY = accessibility "window_position_y";
    windowSizeHeight = accessibility "window_size_height";
    windowSizeWidth = accessibility "window_size_width";
  };
}
