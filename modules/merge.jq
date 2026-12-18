# The current document may include unrelated profiles and GUI-managed fields.
if length != 1 or (.[0] | type) != "object" then error("Expected one Karabiner configuration") end
| if ($patch | length != 1) or ($patch[0] | type != "object") then error("Expected one profile patch") end
| .[0] | ({global:{}, profiles:[]} + $patch[0]) as $wanted
| if ($wanted.global | type != "object") or
     ($wanted.profiles | type != "array" or any(.[]; (.name | type) != "string") or (group_by(.name) | any(length > 1))) or
     ($wanted.selectedProfile != null and all($wanted.profiles[]; .name != $wanted.selectedProfile))
  then error("Invalid profile patch") end
| if has("profiles") and (.profiles | type != "array" or any(.[]; (.name | type) != "string"))
  then error("Invalid Karabiner profiles") end
| if $wanted.global != {} then .global += $wanted.global end
| if $wanted.profiles != [] then
    (.profiles // []) as $old
    | if ($old | group_by(.name) | any(length > 1)) then error("Ambiguous duplicate profile names") end
    | INDEX($wanted.profiles[]; .name) as $managed
    | INDEX($old[]; .name) as $existing
    | .profiles = ([$old[] | . + ($managed[.name] // {})]
                   + [$wanted.profiles[] | select($existing[.name] == null)])
    | if $wanted.selectedProfile != null then .profiles[] |= (.selected = (.name == $wanted.selectedProfile))
      elif $old == [] then .profiles[0].selected = true end
  end
