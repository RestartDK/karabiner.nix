{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types;
  cfg = config.programs.karabiner;
  k = import ../lib { inherit lib; };
  attrs = types.attrsOf types.anything;
  option =
    type: default: description:
    mkOption { inherit type default description; };
  fields = {
    parameters = option attrs { } "Timing and other complex modification parameters.";
    rules =
      option (types.listOf types.raw) [ ]
        "Ordered rule and layer builders or literal Karabiner rules, after named bindings.";
    bindings = option (types.attrsOf (types.attrsOf types.raw)) { } ''
      Named bindings, sorted by order (default 100) and then name. Each has
      manipulators, optional description, conditions and per-device overrides.
      Use overrides.<device>.enable = false to exclude a device.
    '';
    simpleModifications = option (types.nullOr (
      types.listOf types.raw
    )) null "Simple mappings; null inherits or leaves existing mappings untouched.";
    settings =
      option attrs { }
        "Other profile settings to write verbatim. Omitted fields remain under Karabiner's control.";
  };
  profile = types.submodule {
    options = fields // {
      extends =
        option (types.nullOr types.str) null
          "Parent profile. Named bindings inherit by name; ordered rules append.";
    };
  };
  declarative = p: lib.filterAttrs (_: v: v != null) p;
  patch = pkgs.writeText "karabiner-profiles.json" (builtins.toJSON cfg.generatedConfig);
  apply = pkgs.callPackage ./package.nix { };
in
{
  options.programs.karabiner = {
    enable = lib.mkEnableOption "declarative Karabiner-Elements profiles (install the app separately)";
    configPath =
      option types.str "${config.home.homeDirectory}/.config/karabiner/karabiner.json"
        "Writable Karabiner configuration file.";
    devices =
      option (types.attrsOf attrs) { }
        "Named Karabiner device identifiers used in binding overrides.";
    defaults = option (types.submodule {
      options = fields;
    }) { } "Settings, bindings and rules inherited by all profiles.";
    profiles = option (types.attrsOf profile) { } "Profiles to create or update by name.";
    global = option attrs { } "Global preferences to merge into the live configuration.";
    selectedProfile =
      option (types.nullOr types.str) null
        "Profile to select. Leave null to preserve the current selection.";
    generatedConfig = mkOption {
      type = types.attrs;
      readOnly = true;
      description = "Compiled profile patch, available for preview without activation.";
    };
  };
  config = lib.mkIf cfg.enable {
    programs.karabiner.generatedConfig = k.mkConfig {
      inherit (cfg) devices global selectedProfile;
      defaults = declarative cfg.defaults;
      profiles = lib.mapAttrs (_: declarative) cfg.profiles;
    };
    home.activation.karabiner = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${lib.getExe apply} ${patch} ${lib.escapeShellArg cfg.configPath}
    '';
  };
}
