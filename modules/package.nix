{
  writeShellApplication,
  coreutils,
  jq,
}:
writeShellApplication {
  name = "karabiner-apply";
  runtimeInputs = [
    coreutils
    jq
  ];
  runtimeEnv.KARABINER_FILTER = ./merge.jq;
  text = builtins.readFile ./activate.sh;
}
