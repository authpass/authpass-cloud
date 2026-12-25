#!/bin/bash
#
# Tests artifact-cleanup.sh with empty files in a temporary directory.
# Needs bash 4 and GNU find, like the script itself.

set -euo pipefail

script=$(cd "$(dirname "$0")" && pwd)/artifact-cleanup.sh
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
dir=$root/a/b/artifacts
mkdir -p "$dir" "$root/authpass"

# build NAME DAYS -- an artifact of that age, with its manifest
build() {
    echo x >"$dir/$1"
    echo "{\"artifact\": \"$1\"}" >"$dir/$1.manifest.json"
    touch -d "$2 days ago" "$dir/$1" "$dir/$1.manifest.json"
}
fail() { echo "FAILED: $*" >&2; exit 1; }
kept() { [[ -e $dir/$1 && -e $dir/$1.manifest.json ]] || fail "$1 or its manifest is gone"; }
gone() { [[ ! -e $dir/$1 && ! -e $dir/$1.manifest.json ]] || fail "$1 or its manifest is left"; }

build authpass-sideload-1.0.0_1.apk 40
build authpass-sideload-1.0.0_2.apk 39      # mentioned on the website
build authpass-sideload-1.0.0_3.apk 38      # its version is a stable release
build authpass-sideload-1.0.0_4.apk 37      # target of a symlink
build authpass-sideload-1.0.0_5.apk 36
build authpass-sideload-1.0.0_6.apk 4
build authpass-sideload-1.0.0_7.apk 2       # recent, but not among the 2 newest
build authpass-sideload-1.0.0_8.apk 1
build authpass-sideload-1.0.0_9.apk 0
build authpass-1.0.0_1.msix 40              # old, but the newest of its kind
echo 'get authpass-sideload-1.0.0_2.apk' >"$root/authpass/index.html"
echo "release='1.0.0_3'" >"$dir/stable.txt"
ln -s authpass-sideload-1.0.0_4.apk "$dir/authpass-sideload-stable.apk"
ln -s authpass-sideload-1.0.0_8.apk "$dir/authpass-sideload-latest.apk"
ln -s authpass-sideload-1.0.0_8.apk.manifest.json \
    "$dir/authpass-sideload-latest.apk.manifest.json"
echo 1.0.0_8 >"$dir/authpass-sideload-latest.apk.txt"
echo 1.0.0_8 >"$dir/authpass-sideload-latest.apk.manifest.json.txt"
# manifests without an artifact, an old and a new one, and something else
echo '{}' >"$dir/authpass-sideload-0.9.0_1.apk.manifest.json"
touch -d '40 days ago' "$dir/authpass-sideload-0.9.0_1.apk.manifest.json"
echo '{}' >"$dir/authpass-sideload-1.0.0_10.apk.manifest.json"
echo '{}' >"$dir/other.manifest.json"
touch -d '40 days ago' "$dir/other.manifest.json"

clean() { "$script" --dir "$dir" --keep-newest 2 "$@"; }
before=$(ls -l "$dir")
clean >"$root/dry-run.txt"
[[ $(ls -l "$dir") == "$before" ]] || fail 'the dry run changed something'
grep -q 'deletable   : 3 ' "$root/dry-run.txt" || fail 'the dry run lists something else'
clean --apply >/dev/null

gone authpass-sideload-1.0.0_1.apk
gone authpass-sideload-1.0.0_5.apk
gone authpass-sideload-1.0.0_6.apk
gone authpass-sideload-0.9.0_1.apk
for i in 2 3 4 7 8 9; do kept authpass-sideload-1.0.0_$i.apk; done
kept authpass-1.0.0_1.msix
for f in authpass-sideload-1.0.0_10.apk.manifest.json other.manifest.json stable.txt \
    authpass-sideload-stable.apk authpass-sideload-latest.apk \
    authpass-sideload-latest.apk.manifest.json authpass-sideload-latest.apk.txt; do
    [[ -e $dir/$f ]] || fail "$f is gone"
done
clean --apply | grep -q 'nothing to delete' || fail 'a second run deletes more'
"$script" --help | grep -q 'default: 3' || fail 'the default age changed'
echo 'all tests passed'
