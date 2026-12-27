#!/bin/bash
# Downloads the released Linux AppletBuilder, checks it against the pinned checksum, installs it for a
# new user "builder", and copies what the build needs from the checkout into that user's home. Run as
# root (the container's user): AppletBuilder's install.sh installs the system packages; the build and
# the tests then run as the user, as they would on a user's machine (run-as-builder.sh).
#
# Usage: install-appletbuilder.sh <checkout folder> <item in it>...
# Environment: ARCH (x86_64 or aarch64), COMMAND_WORKSHOP_VERSION, APPLETBUILDER_SHA256_X86_64,
#   APPLETBUILDER_SHA256_AARCH64, RUNNER_TEMP.
#
# The same file in every applet's repository: change it in all of them.

checkout="$1"
shift

case "$ARCH" in
    x86_64) expected="$APPLETBUILDER_SHA256_X86_64" ;;
    aarch64) expected="$APPLETBUILDER_SHA256_AARCH64" ;;
    *) echo "::error::unknown architecture $ARCH"; exit 1 ;;
esac
name="AppletBuilder-$COMMAND_WORKSHOP_VERSION-linux-$ARCH"
archive="$RUNNER_TEMP/$name.tar.gz"
url="https://github.com/abra-code/OMC/releases/download/v$COMMAND_WORKSHOP_VERSION/$name.tar.gz"
/usr/bin/curl --fail --location --proto '=https' --tlsv1.2 --silent --show-error --output "$archive" "$url" || exit 1
sum="$(/usr/bin/sha256sum "$archive" | /usr/bin/cut -d ' ' -f 1)"
if [ "$sum" != "$expected" ]; then
    echo "::error::$name.tar.gz has SHA-256 $sum, not the pinned $expected"
    exit 1
fi
/usr/bin/tar -xzf "$archive" -C "$RUNNER_TEMP" || exit 1

/usr/sbin/useradd --create-home builder || exit 1
"$RUNNER_TEMP/$name/install.sh" --yes --no-register --to /home/builder/Applications || exit 1

# Copies the user can write to and beside
copy="/home/builder/$(/usr/bin/basename "$checkout")"
/bin/mkdir -p "$copy" || exit 1
for item in "$@"; do
    /bin/cp -a "$checkout/$item" "$copy/" || exit 1
done
/bin/chown -R builder: /home/builder/Applications "$copy" || exit 1
