#!/bin/sh
# Strict-compile Downhill MTB for every device in manifest.xml, then export a
# signed release .iq. Shared by the Build and Release workflows.
#
# Usage: sh .github/scripts/build.sh <developer_key.der> <output.iq>
#
# Runs inside ghcr.io/blackshadev/garmin-connectiq-tools (Alpine: POSIX sh, no
# bash or xmllint). Run it from the repo root. The key is only read, never
# decoded or deleted here: the caller owns it.
#
# Environment:
#   MANIFEST             manifest to read device IDs from (default: manifest.xml).
#                        The compiler always uses the jungle's manifest.
#   MONKEYBRAINS         compiler jar (default: /connectiq/bin/monkeybrains.jar)
#   GITHUB_STEP_SUMMARY  if set, the per-device table is appended to it

set -u

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <developer_key.der> <output.iq>" >&2
    exit 2
fi

key=$1
iq=$2
manifest=${MANIFEST:-manifest.xml}
jar=${MONKEYBRAINS:-/connectiq/bin/monkeybrains.jar}

if [ ! -f "$key" ]; then
    echo "Developer key not found: $key" >&2
    exit 2
fi
if [ ! -f "$manifest" ]; then
    echo "Manifest not found: $manifest" >&2
    exit 2
fi

monkeyc() {
    java -Xms1g -Dfile.encoding=UTF-8 -jar "$jar" "$@"
}

# One ID per line from every <iq:product id="..."/>.
devices=$(grep -o '<iq:product[[:space:]][^>]*id="[^"]*"' "$manifest" | sed 's/.*id="\([^"]*\)"/\1/')
if [ -z "$devices" ]; then
    echo "No <iq:product> entries found in $manifest" >&2
    exit 2
fi

mkdir -p out "$(dirname "$iq")"

table="| Device | Result |
| --- | --- |"
failed=""

for device in $devices; do
    echo "::group::Compile $device"
    if monkeyc -f monkey.jungle -d "$device" -o "out/$device.prg" -y "$key" -l 3 -w; then
        result="✅ pass"
    else
        result="❌ fail"
        failed="$failed $device"
    fi
    echo "::endgroup::"
    table="$table
| \`$device\` | $result |"
done

summary="## Strict build (-l 3)

$table
"
printf '%s\n' "$summary"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    printf '%s\n' "$summary" >> "$GITHUB_STEP_SUMMARY"
fi

if [ -n "$failed" ]; then
    echo "Strict build failed for:$failed. Skipping export." >&2
    exit 1
fi

echo "Exporting signed release package to $iq"
monkeyc -e -r -w -l 3 -f monkey.jungle -y "$key" -o "$iq"
status=$?
if [ "$status" -ne 0 ]; then
    echo "Export failed (exit $status)." >&2
fi
exit "$status"
