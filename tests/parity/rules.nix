k:
let
  condition = k.ifApp "app";
  rule = k.rule {
    description = "new";
    conditions = [
      condition
      (k.unless (k.ifVar "n"))
    ];
    manipulators = [
      (k.map {
        from = "a";
        conditions = [ (k.ifEventChanged { }) ];
        to = "b";
      })
      (k.mapDoubleTap {
        from = "c";
        to = "d";
      })
      { e = k.toKey "f"; }
    ];
  };
  shared =
    k.withCondition
      [ condition (k.ifVar "n") ]
      [
        (k.mapDoubleTap {
          from = "a";
          to = "b";
        })
        (k.map {
          from = "m";
          to = "n";
        })
      ];
in
{
  parameters = k.defaultComplexModificationsParameters;
  complex = k.complexModifications {
    rules = [
      rule
      {
        description = "empty";
        manipulators = [ ];
      }
    ];
    parameters = {
      "basic.to_if_alone_timeout_milliseconds" = 555;
      "double_tap.delay_milliseconds" = 250;
      "layer.delay_milliseconds" = 300;
    };
  };
  helpers = k.complexModifications {
    rules = [
      (k.rule {
        description = "group";
        manipulators = [
          shared
          (k.withModifier
            {
              mandatory = "⌘⌥";
              optional = "any";
            }
            [
              (k.map {
                from = "x";
                modifiers = "⌘";
                optionalModifiers = "⌃";
                to = "y";
              })
              (k.map {
                from = "a";
                modifiers = "any";
                to = "b";
              })
            ]
          )
          (k.withMapper [ "s" "d" ] (from: to: k.map { inherit from to; }))
          (k.withMapper {
            x = "y";
            z = "a";
          } (from: to: k.map { inherit from to; }))
          (k.withModifier "optionalAny" { a = k.toKey "b"; })
        ];
      })
    ];
  };
}
