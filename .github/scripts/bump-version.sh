#!/bin/sh
# Work out the next app version from the version attribute of <iq:application>
# in manifest.xml (not <iq:manifest version="3">). Used by the Release workflow.
#
# Usage: sh .github/scripts/bump-version.sh [--write] <patch|minor|major> <manifest.xml>
#
# Prints the next version (X.Y.Z) on stdout. With --write it also rewrites the
# application's version attribute in the manifest, and nothing else.
# Exits non-zero with a message on stderr if the bump kind is invalid, or if
# the application version is missing or isn't strict X.Y.Z (digits only).
#
# POSIX sh with grep/sed only, so it runs in the tools container and locally.

set -eu

usage() {
    echo "Usage: $0 [--write] <patch|minor|major> <manifest.xml>" >&2
    exit 2
}

write=false
if [ "${1:-}" = "--write" ]; then
    write=true
    shift
fi
[ "$#" -eq 2 ] || usage

kind=$1
manifest=$2

case "$kind" in
    patch | minor | major) ;;
    *)
        echo "Invalid bump kind '$kind': expected patch, minor or major." >&2
        exit 2
        ;;
esac

if [ ! -f "$manifest" ]; then
    echo "Manifest not found: $manifest" >&2
    exit 1
fi

# The <iq:application ...> start tag is on one line in this repo's manifest.
app_tag=$(grep -o '<iq:application[[:space:]][^>]*>' "$manifest" || true)
if [ -z "$app_tag" ]; then
    echo "No <iq:application> element found in $manifest." >&2
    exit 1
fi
if [ "$(printf '%s\n' "$app_tag" | wc -l)" -ne 1 ]; then
    echo "Expected exactly one <iq:application> element in $manifest." >&2
    exit 1
fi

if ! printf '%s\n' "$app_tag" | grep -q '[[:space:]]version="'; then
    echo "<iq:application> in $manifest has no version attribute (expected version=\"X.Y.Z\")." >&2
    exit 1
fi
current=$(printf '%s\n' "$app_tag" | sed 's/.*[[:space:]]version="\([^"]*\)".*/\1/')

if ! printf '%s\n' "$current" | grep -Eq '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'; then
    echo "Application version '$current' in $manifest isn't strict X.Y.Z (digits only)." >&2
    exit 1
fi

major=${current%%.*}
rest=${current#*.}
minor=${rest%%.*}
patch=${rest#*.}

case "$kind" in
    patch) patch=$((patch + 1)) ;;
    minor)
        minor=$((minor + 1))
        patch=0
        ;;
    major)
        major=$((major + 1))
        minor=0
        patch=0
        ;;
esac
next="$major.$minor.$patch"

if [ "$write" = true ]; then
    tmp="$manifest.tmp.$$"
    sed "/<iq:application[[:space:]]/s/\([[:space:]]version=\"\)[^\"]*\"/\1$next\"/" "$manifest" > "$tmp"
    mv "$tmp" "$manifest"
fi

echo "$next"
