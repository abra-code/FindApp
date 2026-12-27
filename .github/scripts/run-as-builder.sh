#!/bin/bash
# Runs a command as the user "builder" (made by install-appletbuilder.sh), in that user's home.
#
# Usage: run-as-builder.sh <command> [<argument>...]
#
# The same file in every applet's repository: change it in all of them.

exec /usr/sbin/runuser -u builder -- /bin/bash --noprofile --norc -c 'cd "$HOME" && "$@"' run-as-builder "$@"
