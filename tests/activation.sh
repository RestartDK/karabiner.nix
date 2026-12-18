#!/usr/bin/env bash
set -euo pipefail
patch=$1
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
file="$work/a directory/karabiner.json"
export KARABINER_FILTER=modules/merge.jq
apply() { bash -euo pipefail modules/activate.sh "$@" "$file"; }
apply --dry-run "$patch" > "$work/preview.json"
[[ ! -e $file ]]
apply "$patch"
cmp "$work/preview.json" "$file"
jq -e '.profiles[0].selected and .profiles[0].name == "Default" and .profiles[1].name == "Games"' "$file" >/dev/null
cat > "$file" <<'JSON'
{"global":{"check_for_updates_on_startup":true},"profiles":[{"name":"Unmanaged","selected":true,"devices":[{"ignore":true}]},{"name":"Default","selected":false,"devices":[{"identifiers":{"vendor_id":42}}],"simple_modifications":[{"from":{"key_code":"k"},"to":[{"key_code":"j"}]}]}]}
JSON
apply "$patch"
jq -e '.global == {check_for_updates_on_startup:true,show_in_menu_bar:false} and
  .profiles[0] == {name:"Unmanaged",selected:true,devices:[{ignore:true}]} and
  .profiles[1].devices == [{identifiers:{vendor_id:42}}] and
  .profiles[1].simple_modifications[0].to[0].key_code == "j" and
  .profiles[1].complex_modifications.rules[0].description == "Hyper" and
  .profiles[2].simple_modifications[0].to[0].key_code == "b"' "$file" >/dev/null
echo '{"selectedProfile":"Missing","profiles":[]}' > "$work/invalid.json"
if apply "$work/invalid.json" 2>/dev/null; then echo 'Accepted an invalid patch' >&2; exit 1; fi
ln "$file" "$work/first"
apply "$patch"
[[ "$work/first" -ef "$file" ]]
jq '.selectedProfile = "Games"' "$patch" > "$work/select.json"
apply "$work/select.json"
jq -e '[.profiles[] | select(.selected) | .name] == ["Games"]' "$file" >/dev/null
for broken in '' '{' 'null' '{} {}' '{"profiles":{}}' '{"profiles":[{"name":"A"},{"name":"A"}]}'; do
  printf '%s' "$broken" > "$file"
  if apply "$patch" 2>/dev/null; then echo "Overwrote invalid input: $broken" >&2; exit 1; fi
  [[ $(cat "$file") == "$broken" ]]
done
mv "$file" "$work/original"
ln -s "$work/original" "$file"
if apply "$patch" 2>/dev/null; then echo 'Replaced existing symlink' >&2; exit 1; fi
[[ -L $file ]]
echo 'Activation: fresh, existing, repeat, selection, malformed, duplicate and symlink cases passed'
