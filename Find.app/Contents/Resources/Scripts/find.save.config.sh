#!/bin/sh
# Saves the current control values under the name typed in the Config combo.
#
# This handler deliberately does NOT source find.library.sh. That library normalizes
# ActionUI values on the way in - "none" becomes "" and "true" becomes "1" - which is
# right for building a find command and wrong for a config file, because a config is
# replayed through omc_dialog_control and ActionUI only accepts its own spellings.
# Everything here therefore reads the raw environment.

config_name="$OMC_ACTIONUI_VIEW_2_VALUE"
if [ -z "$config_name" ]; then
	"$OMC_OMC_SUPPORT_PATH/alert" --level caution --title "Find" --ok "OK" \
		"Name the config before saving it."
	exit 1
fi

case "$config_name" in
	*/*)
		"$OMC_OMC_SUPPORT_PATH/alert" --level caution --title "Find" --ok "OK" \
			"A config name cannot contain a slash."
		exit 1
		;;
esac

# The same folder find.library.sh uses (which, sourced by the window's init, has already moved
# an older Find's folder there): the engine's OMC_APP_DATA_PATH, else the folder Find always
# used; and that older folder while it is still there and the new one is not (a move that failed)
legacy_app_support_dir="$HOME/Library/Application Support/com.abracode.Find"
app_support_dir="${OMC_APP_DATA_PATH:-$legacy_app_support_dir}"
if [ ! -e "$app_support_dir" ] && [ -d "$legacy_app_support_dir" ]; then
	app_support_dir="$legacy_app_support_dir"
fi
configs_dir="$app_support_dir/Configs"
/bin/mkdir -p "$configs_dir"
selected_config="$configs_dir/$config_name"
partial_config="$selected_config.saving.$$"
/bin/rm -f "$partial_config"

while IFS=$'\t' read -r CONTROL_ID CONTROL_KEY DEFAULT_VALUE; do
	if [ -z "$CONTROL_ID" ]; then
		continue
	fi
	# defaults.tsv is app-owned, but this value is about to be dereferenced by name
	case "$CONTROL_KEY" in
		OMC_ACTIONUI_VIEW_*_VALUE)
			;;
		*)
			continue
			;;
	esac
	# obtain the current value for each key named in defaults.tsv
	eval "CONTROL_VALUE=\$$CONTROL_KEY"
	# %s, never the value as a format string: a value containing % is legitimate
	printf '%s\t%s\n' "$CONTROL_ID" "$CONTROL_VALUE" >> "$partial_config"
done < "$OMC_APP_BUNDLE_PATH/Contents/Resources/defaults.tsv"

# rename last, so an interrupted save leaves the previous config intact
/bin/mv "$partial_config" "$selected_config"

# The Config dropdown was built from the folder this just wrote into, so it is now a
# list short. Refreshing is the library's job and this handler deliberately does not
# source the library, so ask the handler whose job it already is.
"$OMC_OMC_SUPPORT_PATH/omc_next_command" "$OMC_CURRENT_COMMAND_GUID" "find.update.all.controls"
