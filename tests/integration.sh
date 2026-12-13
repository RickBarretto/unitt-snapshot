#!/usr/bin/env bash
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
packages="$work/.arturo/packages"
mkdir -p "$packages/cache/snapshot/1.0.0" "$packages/specs/snapshot" "$work/project/specs" "$packages/bin"
for dep in unitt climax progressive; do
    for part in cache specs; do
        ln -s "$HOME/.arturo/packages/$part/$dep" "$packages/$part/$dep"
    done
done
cp -R "$repo/src" "$repo/info.art" "$packages/cache/snapshot/1.0.0/"
sed 's|src/snapshot"|src/snapshot.art"|' "$repo/info.art" > "$packages/specs/snapshot/1.0.0.art"
echo 'version: 1.0.0' >> "$packages/specs/snapshot/1.0.0.art"
printf '#!/usr/bin/env bash\narturo "%s" "$@"\n' \
    "$packages/cache/snapshot/1.0.0/src/app.art" > "$packages/bin/snapshot"
chmod +x "$packages/bin/snapshot"
export PATH="$packages/bin:$PATH"
export HOME="$work"

run() { unitt --no-progress --no-color "$@"; }
update() { snapshot update --no-progress --no-color "$@"; }
expect_failure() {
    local status=0
    "$@" || status=$?
    test "$status" = 1
}

cd "$work/project"
printf '%s\n' 'plugins: ["snapshot"]' > config.art
cat > specs/first.spec.art <<'ART'
it "first case" [
    snapshot "nested/greeting.txt" "hello\n"
    snapshot.json "record.json" #[z: @[#[b: 1 a: 2]] a: true]
    snapshot.art "config.art" #[label: "title"]
    snapshot.binary "data.bin" to :binary [0 128 255]
]
it "second case" [snapshot "second.txt" "second"]
ART
printf '%s\n' 'it "another file" [snapshot "another.txt" "another"]' > specs/another.spec.art
expect_failure run --reporter json > "$work/missing.json"
test ! -e specs/snapshots
case_id=$(python3 - "$work/missing.json" <<'PY'
import json
import sys

report = json.load(open(sys.argv[1]))
file = next(file for file in report["files"] if file["path"] == "specs/first.spec.art")
case = file["tree"]["children"][0]
assert "missing" in case["assertions"][0]["details"]["message"]
print(case["id"])
PY
)
update --file specs/first.spec.art --case "$case_id"
test ! -e specs/snapshots/second.txt
test ! -e specs/snapshots/another.txt
test -f specs/snapshots/config.art
printf 'hello\n' | cmp - specs/snapshots/nested/greeting.txt
printf '\000\200\377' | cmp - specs/snapshots/data.bin
python3 - <<'PY'
import json
from pathlib import Path

record = json.loads(Path("specs/snapshots/record.json").read_bytes())
assert list(record) == ["a", "z"] and list(record["z"][0]) == ["a", "b"]
PY
update --jobs 2
before=$(stat -c '%i %y' specs/snapshots/nested/greeting.txt)
update --jobs 2
test "$before" = "$(stat -c '%i %y' specs/snapshots/nested/greeting.txt)"
run --jobs 2

printf 'old\n' > specs/snapshots/nested/greeting.txt
printf '\000\201\377' > specs/snapshots/data.bin
expect_failure run --output full > "$work/diff"
grep -Fq 'Line 1, column 1' "$work/diff"
grep -Fq 'Byte offset 0x0001' "$work/diff"
printf 'old\n' | cmp - specs/snapshots/nested/greeting.txt

ln specs/snapshots/nested/greeting.txt specs/snapshots/nested/.unitt-snapshot-lock-greeting.txt
expect_failure update --file specs/first.spec.art --output full > "$work/collision"
grep -Fq 'Snapshot update collision' "$work/collision"
printf 'old\n' | cmp - specs/snapshots/nested/greeting.txt
test -f specs/snapshots/nested/.unitt-snapshot-lock-greeting.txt
test -z "$(find specs/snapshots -name '.unitt-snapshot-stage-*' -print)"
rm specs/snapshots/nested/.unitt-snapshot-lock-greeting.txt
update --file specs/first.spec.art
run

UNITT_SNAPSHOT_DIR=fixtures update --file specs/another.spec.art
printf another | cmp - fixtures/another.txt
UNITT_SNAPSHOT_DIR=fixtures run --file specs/another.spec.art
ln -s "$work" fixtures/link
cat > invalid.art <<'ART'
it "rejects unsafe paths" [
    snapshot "../escaped.txt" "escape"
    snapshot "link/escaped.txt" "escape"
    snapshot "/escaped.txt" "escape"
]
it "reports a write failure" [snapshot "another.txt/child.txt" "blocked"]
ART
UNITT_SNAPSHOT_DIR=fixtures expect_failure update --file invalid.art --output full > "$work/invalid"
grep -Fq 'symbolic links' "$work/invalid"
grep -Fq 'Snapshot: another.txt/child.txt' "$work/invalid"
test ! -e "$work/escaped.txt"
printf another | cmp - fixtures/another.txt

cat > direct.art <<'ART'
import "unitt"!
import "snapshot"!
it "direct usage" [snapshot "another.txt" "another"]
unitt\report 'full
ART
arturo direct.art

cat > reporter.art <<'ART'
unitt\registerReporter 'snapshotAssertions $[report options][
    file: first report\files
    case: first file\tree\children
    assertion: first case\assertions
    assertion\expression
]
ART
printf '%s\n' 'reporters: ["./reporter.art"]' >> config.art
run --file specs/another.spec.art --reporter snapshotAssertions | grep -Fx 'Snapshot: another.txt'

cat > outside.art <<'ART'
snapshot "outside.txt" "outside"
ART
if update --file outside.art > "$work/outside"; then exit 1; fi
grep -Fq "requires a running test case" "$work/outside"
test ! -e specs/snapshots/outside.txt

cp -R "$repo/example" "$work/example"
(cd "$work/example" && run)
