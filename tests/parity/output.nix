k: fixtures:
let
  config = builtins.fromJSON (builtins.readFile ./profiles.json);
in
{
  global = k.writeToGlobal config { check_for_updates_on_startup = false; };
  profile = k.writeToProfile {
    inherit config;
    name = "first";
    rules = [
      (k.rule {
        description = "new";
        manipulators = [
          (k.map {
            from = "a";
            to = "b";
          })
        ];
      })
    ];
    simpleModifications = [
      (k.map {
        from = "x";
        to = "y";
      })
    ];
  };
  fromFile = k.importJson "${fixtures}/import.json";
  fromProfile = k.importProfile {
    name = "first";
    file = ./profiles.json;
  };
}
