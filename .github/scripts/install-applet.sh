#!/bin/bash
# Installs an applet's release archive with its own install.sh, as root on a fresh system, and checks
# what every applet needs: its libraries and its registration are found, and its engine's programs run.
# The applet is then in ~/Applications, for the applet's own check.
#
# Usage: install-applet.sh <applet name>
# Environment: VERSION, ARCH; the archive and its .sha256 file are in $RUNNER_TEMP/dist.
#
# The same file in every applet's repository: change it in all of them.

name="$1"
folder="$name-$VERSION-linux-$ARCH"

cd "$RUNNER_TEMP/dist" || exit 1
/usr/bin/sha256sum -c "$folder.tar.gz.sha256" || exit 1
/usr/bin/tar -xzf "$folder.tar.gz" || exit 1
# As root: the packages are installed without asking. The applet goes to root's ~/Applications and is
# registered (app list, Services list) as for a user, which --check counts
"./$folder/install.sh" --yes || exit 1
app="$HOME/Applications/$name.app"
"$app/Contents/Linux/install-applet.sh" --check || exit 1

# A program of the archive's own runs: the engine's plister reads the applet's version
read_version="$("$app/Contents/Frameworks/Command.framework/Support/plister" get value "$app/Contents/Info.plist" /CFBundleVersion)"
if [ "$read_version" != "$VERSION" ]; then
    echo "::error::$name's plister read version '$read_version', expected $VERSION"
    exit 1
fi
echo "$name $read_version installed"
