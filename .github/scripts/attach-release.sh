#!/bin/bash
# Checks the archives in $RUNNER_TEMP/release against their .sha256 files and uploads them all to the
# GitHub release of the tag, which must exist; files of the same name are replaced.
#
# Usage: attach-release.sh <tag>
# Environment: GH_TOKEN, GITHUB_REPOSITORY, RUNNER_TEMP.
#
# The same file in every applet's repository: change it in all of them.

cd "$RUNNER_TEMP/release" || exit 1
/usr/bin/sha256sum -c ./*.sha256 || exit 1
/usr/bin/gh release upload "$1" ./* --clobber -R "$GITHUB_REPOSITORY"
