#!/bin/sh
# Tests/15-data-folder.test.sh - where Find keeps its recents and configs.
#
# The engine names the applet's data folder (OMC_APP_DATA_PATH: ~/Library/Application
# Support/Find on macOS, $XDG_DATA_HOME/Find on Linux). Find used
# ~/Library/Application Support/com.abracode.Find before, so find.library.sh moves that folder
# to the new one once. A file of its own: omctest gives each file a fresh home, and the other
# files create the data folder as they save things, which would hide the move.
. "${OMCTEST_LIB:?set OMCTEST_LIB, or run via: appletbuilder test}"
. "$OMCTEST_TESTS/lib.test.find.sh"

section "preconditions"
check "omctest exports the engine's data folder (API 9)" "yes" \
    "$([ "${OMCTEST_API_VERSION:-0}" -ge 9 ] && [ -n "$OMC_APP_DATA_PATH" ] && echo yes || echo no)"
check "and it does not exist yet" "no" "$([ -e "$OMC_APP_DATA_PATH" ] && echo yes || echo no)"

legacy="$HOME/Library/Application Support/com.abracode.Find"

section "with no older folder, the library uses the engine's folder"
check "the engine's folder" "$OMC_APP_DATA_PATH" "$(find_eval 'printf %s "$app_support_dir"')"
check "and nothing was made by naming it" "no" "$([ -e "$OMC_APP_DATA_PATH" ] && echo yes || echo no)"

section "a move that fails leaves the data where it was, and uses it there"
/bin/mkdir -p "$legacy/Configs"
printf '/old/place\n' > "$legacy/recent_locations"
data_parent="$(/usr/bin/dirname "$OMC_APP_DATA_PATH")"
/bin/mkdir -p "$data_parent"
/bin/chmod a-w "$data_parent"
check "the library falls back to the older folder" "$legacy" "$(find_eval 'printf %s "$app_support_dir"' 2>/dev/null)"
check "which still holds the recents" "/old/place" "$(/usr/bin/head -n 1 "$legacy/recent_locations" 2>/dev/null)"
check "and no empty new folder was started" "no" "$([ -e "$OMC_APP_DATA_PATH" ] && echo yes || echo no)"
/bin/chmod u+w "$data_parent"

section "an older Find's folder moves to the engine's, once"
check "the library uses the engine's folder" "$OMC_APP_DATA_PATH" "$(find_eval 'printf %s "$app_support_dir"')"
check "with the older recents in it" "/old/place" "$(/usr/bin/head -n 1 "$OMC_APP_DATA_PATH/recent_locations" 2>/dev/null)"
check "and its configs folder" "yes" "$([ -d "$OMC_APP_DATA_PATH/Configs" ] && echo yes || echo no)"
check "the older folder is gone" "no" "$([ -e "$legacy" ] && echo yes || echo no)"
# An older folder that appears again later (an older Find run since) is not merged in
/bin/mkdir -p "$legacy"
printf '/older/again\n' > "$legacy/recent_locations"
check "a second older folder does not replace the new one" "/old/place" \
    "$(find_eval '/usr/bin/head -n 1 "$app_support_dir/recent_locations"')"
check "and is left where it is" "yes" "$([ -d "$legacy" ] && echo yes || echo no)"

omctest_end
