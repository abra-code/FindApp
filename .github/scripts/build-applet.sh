#!/bin/bash
# Builds an applet, runs its tests and makes its release archive with AppletBuilder's
# make-applet-linux-release.sh, as the user "builder", and puts the archive with its .sha256 file into
# $RUNNER_TEMP/dist.
#
# Usage: build-applet.sh [<option of make-applet-linux-release.sh>...] <path/to/Applet.app>
#   The path is relative to the user's home, where install-appletbuilder.sh put the applet.
#
# The same file in every applet's repository: change it in all of them.

scripts="$(CDPATH= cd -P -- "$(/usr/bin/dirname "$0")" && pwd)"

/bin/bash "$scripts/run-as-builder.sh" /home/builder/Applications/AppletBuilder.app/Contents/Resources/Linux/make-applet-linux-release.sh "$@" dist || exit 1
/bin/mkdir -p "$RUNNER_TEMP/dist" || exit 1
/bin/cp /home/builder/dist/*.tar.gz /home/builder/dist/*.tar.gz.sha256 "$RUNNER_TEMP/dist/" || exit 1
/bin/ls -l "$RUNNER_TEMP/dist"
