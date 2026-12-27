#!/bin/bash
# Reads the version of an applet and the commit of its checkout, and checks that the ref may be built
# and attached: a tag must be "v" and the applet's CFBundleVersion, and only a tag's archives can be
# attached to a release. Writes version= and commit= to the step's outputs.
#
# Usage: read-version.sh <path/to/Applet.app>
# Environment: REF and ATTACH (the workflow's inputs), COMMAND_WORKSHOP_VERSION, GITHUB_OUTPUT.
#
# The same file in every applet's repository: change it in all of them.

app="$1"
plist="$app/Contents/Info.plist"
repo="$(/usr/bin/dirname "$app")"

# The <string> on the line after <key>CFBundleVersion</key> (the plist is XML)
version="$(/usr/bin/sed -n '/<key>CFBundleVersion<\/key>/{n;s/.*<string>\([0-9][0-9.]*\)<\/string>.*/\1/p;}' "$plist" | /usr/bin/head -n 1)"
commit="$(/usr/bin/git -C "$repo" rev-parse HEAD)"
if [ -z "$version" ] || [ -z "$commit" ]; then
    echo "::error::cannot read the version ('$version') from $plist or the commit ('$commit')"
    exit 1
fi

/usr/bin/git -C "$repo" show-ref --verify --quiet "refs/tags/$REF"
tagged=$?
if [ "$tagged" -eq 0 ] && [ "$REF" != "v$version" ]; then
    echo "::error::the tag $REF does not match the version $version in $plist (expected v$version)"
    exit 1
fi
if [ "$tagged" -ne 0 ] && [ "$ATTACH" != none ]; then
    echo "::error::$REF is not a tag: only a tag's archives can be attached to a release"
    exit 1
fi

# An older engine than the applet asks for makes an archive that warns at every start: good enough for
# a trial, not for a release. An applet that names no version takes any
manifest="$app/Contents/Resources/Command.json"
required=""
if [ -f "$manifest" ]; then
    required="$(/usr/bin/sed -n 's/.*"REQUIRED_OMC_VERSION": *"\([0-9][0-9.]*\)".*/\1/p' "$manifest" | /usr/bin/sort -V | /usr/bin/tail -n 1)"
fi
if [ -n "$required" ]; then
    lowest="$(printf '%s\n' "$required" "$COMMAND_WORKSHOP_VERSION" | /usr/bin/sort -V | /usr/bin/head -n 1)"
    if [ "$lowest" != "$required" ]; then
        message="$app requires Command Workshop $required, and this workflow builds with $COMMAND_WORKSHOP_VERSION"
        if [ "$ATTACH" != none ]; then
            echo "::error::$message: update COMMAND_WORKSHOP_VERSION and its checksums before attaching"
            exit 1
        fi
        echo "::warning::$message: for a trial only"
    fi
fi

{
    echo "version=$version"
    echo "commit=$commit"
} >> "$GITHUB_OUTPUT" || exit 1
echo "version $version, commit $commit"
