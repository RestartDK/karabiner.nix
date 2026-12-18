# Invoked by writeShellApplication with errexit, nounset and pipefail.
preview=false
if [[ ${1:-} == --dry-run ]]; then
  preview=true
  shift
fi
if [[ $# -lt 1 || $# -gt 2 || $1 == --help ]]; then
  echo 'Usage: karabiner-apply [--dry-run] PATCH.json [karabiner.json]' >&2
  [[ ${1:-} == --help ]] && exit 0
  exit 2
fi
patch=$1
file=${2:-"$HOME/.config/karabiner/karabiner.json"}
merge() { jq -se --slurpfile patch "$patch" -f "$KARABINER_FILTER"; }
umask 077
if [[ -L $file || ( -e $file && ! -f $file ) ]]; then
  echo "Refusing to replace non-regular file: $file" >&2
  exit 1
fi
if $preview; then
  if [[ -f $file ]]; then merge < "$file"; else echo '{}' | merge; fi
  exit 0
fi
mkdir -p "$(dirname "$file")"
tmp=$(mktemp "$file.new.XXXXXXXX")
trap 'rm -f "$tmp"' EXIT
if [[ -f $file ]]; then
  before=$(cksum < "$file")
  merge < "$file" > "$tmp"
  if jq -es 'length == 2 and .[0] == .[1]' "$file" "$tmp" > /dev/null; then
    exit 0
  fi
  if [[ $(cksum < "$file") != "$before" ]]; then
    echo "Karabiner configuration changed during activation; not overwriting it" >&2
    exit 1
  fi
  mv -f "$tmp" "$file"
else
  echo '{}' | merge > "$tmp"
  ln "$tmp" "$file"
fi
