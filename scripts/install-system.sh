#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
umask 022

script_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_dir=$(dirname -- "$script_dir")
source "$script_dir/system/paths.sh"
source "$script_dir/system/changes.sh"
source "$script_dir/system/sddm-theme.sh"

usage() {
    printf '%s\n' \
        'Usage: install-system.sh {preview|install|uninstall} sddm [options]' \
        '  --config PATH     Local drop-in (default: /etc/sddm.conf.d/90-dotfiles.conf)' \
        '  --theme-dir PATH  Theme parent (default: /usr/local/share/sddm/themes)' \
        '  --qt auto|5|6    Greeter version (default: auto, prefers Qt 6)' \
        '  --replace-config  Back up and replace an existing regular drop-in' \
        '  --root DIR        Use an existing isolated directory instead of /'
}

fail() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

if [[ ${1:-} == --help || ${1:-} == -h ]]; then
    usage
    exit 0
fi
[[ $# -ge 2 && $2 == sddm ]] || { usage >&2; exit 2; }
action=$1
case $action in
    preview|install|uninstall) ;;
    *) usage >&2; exit 2 ;;
esac
shift 2

root=/
config_path=/etc/sddm.conf.d/90-dotfiles.conf
theme_parent=/usr/local/share/sddm/themes
theme_name=sugar-candy-dotfiles
requested_qt=auto
replace_config=false
while (( $# )); do
    case $1 in
        --root|--config|--theme-dir|--qt)
            [[ $# -ge 2 ]] || fail "$1 needs a value."
            case $1 in
                --root) root=$2 ;;
                --config) config_path=$2 ;;
                --theme-dir) theme_parent=$2 ;;
                --qt) requested_qt=$2 ;;
            esac
            shift 2
            ;;
        --replace-config) replace_config=true; shift ;;
        *) fail "Unknown option: $1" ;;
    esac
done

[[ $requested_qt == auto || $requested_qt == 5 || $requested_qt == 6 ]] || fail '--qt must be auto, 5, or 6.'
[[ $root == /* && -d $root ]] || fail '--root must be an existing absolute directory.'
[[ $(realpath -e -- "$root") == "$root" ]] || fail '--root must be a resolved path without symlinks.'
[[ $root == / || $EUID != 0 ]] || fail 'Run isolated installs as a normal user, without sudo.'
[[ $action == preview || $root != / || $EUID == 0 ]] || fail 'Live installs and uninstalls require root.'
[[ $config_path == /*/*.conf && $config_path != /etc/sddm.conf ]] || fail '--config must name an absolute drop-in .conf file, not the main config.'
check_absolute_path "$config_path"
check_absolute_path "$theme_parent"

theme_path=$theme_parent/$theme_name
state_path=/var/lib/dotfiles/sddm
check_separate_paths "$config_path" "$theme_path"
check_separate_paths "$config_path" "$state_path"
check_separate_paths "$theme_path" "$state_path"
check_separate_paths "$config_path" /etc/sddm.conf
check_separate_paths "$theme_path" /etc/sddm.conf

config=${root%/}$config_path
theme=${root%/}$theme_path
state=${root%/}$state_path
main_config=${root%/}/etc/sddm.conf
source_config=$repo_dir/system-packages/sddm/etc/sddm.conf
source_theme=$repo_dir/system-packages/sddm/usr/local/share/sddm/themes/$theme_name

render_config() {
    awk -v theme_dir="$theme_parent" '/^ThemeDir=/ {$0 = "ThemeDir=" theme_dir} { print }' "$source_config"
}

check_sddm_settings() {
    local file
    local -a later_configs=()
    check_target_path "$main_config"
    for file in "${config%/*}"/*.conf; do
        if [[ $file > $config && ( -e $file || -L $file ) ]]; then
            check_target_path "$file"
            [[ -f $file ]] || fail "Not a regular config: $file"
            later_configs+=("$file")
        fi
    done
    if [[ -e $main_config ]]; then
        [[ -f $main_config ]] || fail "Not a regular config: $main_config"
        later_configs+=("$main_config")
    fi
    if (( ${#later_configs[@]} )); then
        render_config | awk '
            function trim(str) { sub(/^[[:space:]]+/, "", str); sub(/[[:space:]]+$/, "", str); return str }
            FNR == 1 { section = "" }
            /^[[:space:]]*[#;]/ { next }
            /^[[:space:]]*\[/ { section = $0; sub(/^[[:space:]]*\[/, "", section); sub(/\].*$/, "", section); next }
            index($0, "=") {
                split_at = index($0, "=")
                key = section "/" trim(substr($0, 1, split_at - 1))
                value = trim(substr($0, split_at + 1))
                if (FILENAME == "-") expected[key] = value
                else if (key in expected) { values[key] = value; locations[key] = FILENAME }
            }
            END {
                for (key in values) if (values[key] != expected[key]) {
                    print "Conflicting SDDM setting: " locations[key] " (" key ")" > "/dev/stderr"
                    conflict = 1
                }
                exit conflict
            }
        ' - "${later_configs[@]}" || fail 'Resolve the higher-priority config before installing.'
    fi
}

print_paths() {
    printf 'Config: %s\nTheme:  %s\nState:  %s\n' "$config" "$theme" "$state"
}

check_installation() {
    check_target_path "$config"
    check_target_path "$theme"
    check_target_path "$state"
    if [[ $action != uninstall ]]; then
        [[ -f $source_config && ! -L $source_config ]] || fail 'Missing regular source config.'
        check_tree "$source_theme"
        [[ -f $source_theme/Main.qml && -f $source_theme/metadata.desktop ]] || fail 'The source theme is missing Main.qml or metadata.desktop.'
        check_sddm_settings
    fi

    if [[ -e $state ]]; then
        [[ -d $state ]] || fail "Not an installer state directory: $state"
        if [[ $action == preview && ! -x $state ]]; then
            printf '%s\n' 'An installation exists. Root access is required to verify its records before an update.'
            print_paths
            exit 0
        fi
        check_tree "$state"
        [[ -f $state/paths && -f $state/signatures ]] || fail "Incomplete installation records: $state"
        [[ $(<"$state/paths") == "$config_path"$'\n'"$theme_path" ]] || fail 'Use the same config and theme paths as the existing installation.'
        [[ -f $config && -d $theme ]] || fail 'Installed files are missing; no changes were made.'
        check_tree "$theme"
        local current_signatures
        current_signatures=$(signatures "$config" "$theme") || fail 'Cannot verify installed files.'
        [[ $current_signatures == "$(<"$state/signatures")" ]] || fail 'Installed files have changed; no changes were made.'
    elif [[ $action != uninstall ]]; then
        [[ ! -e $theme ]] || fail "An unmanaged theme already exists: $theme"
        if [[ -e $config ]]; then
            [[ -f $config ]] || fail "Not a regular config: $config"
            $replace_config || fail "Config exists: $config (use --replace-config to keep a backup)."
        fi
    fi
}

if [[ $action != uninstall ]]; then select_sddm_qt "$requested_qt"; fi
check_installation
print_paths
if [[ $action == preview ]]; then
    if [[ -d $state ]]; then
        printf '%s\n' 'Would verify and update the tracked config and theme.'
    elif [[ -e $config ]]; then
        printf '%s\n' 'Would back up the existing drop-in and install the config and theme.'
    else
        printf '%s\n' 'Would install the config and theme.'
    fi
    exit 0
fi
skip_missing_installation() {
    if [[ $action == uninstall && ! -d $state ]]; then
        printf '%s\n' 'No managed SDDM installation to remove.'
        exit 0
    fi
}
skip_missing_installation

command -v flock >/dev/null || fail 'The installer requires flock (part of util-linux).'
mkdir -p -- "${state%/*}"
exec {lock_fd}<"${state%/*}"
flock -n "$lock_fd" || fail 'Another system config operation is running.'
check_installation
skip_missing_installation
mkdir -p -- "${config%/*}" "${theme%/*}"
start_changes "$config" "$theme" "$state"
config_stage=${stages[0]}
theme_stage=${stages[1]}
state_stage=${stages[2]}

if [[ $action == uninstall ]]; then
    if [[ -f $state/original.conf ]]; then
        cp -a -- "$state/original.conf" "$config_stage/new"
    fi
    apply_changes
    printf '%s\n' 'Removed managed SDDM files and restored the prior drop-in if one was saved.'
    exit 0
fi

render_config > "$config_stage/new"
chmod 644 "$config_stage/new"
prepare_sddm_theme "$source_theme" "$theme_stage/new" "$selected_qt"
mkdir -m 700 -- "$state_stage/new"
if [[ -f $state/original.conf ]]; then
    cp -a -- "$state/original.conf" "$state_stage/new/original.conf"
elif [[ ! -e $state && -f $config ]]; then
    cp -a -- "$config" "$state_stage/new/original.conf"
fi
printf '%s\n' "$config_path" "$theme_path" > "$state_stage/new/paths"
signatures "$config_stage/new" "$theme_stage/new" > "$state_stage/new/signatures"
if [[ -d $state ]] && cmp -s -- "$state/signatures" "$state_stage/new/signatures"; then
    printf '%s\n' 'SDDM files are already up to date.'
    exit 0
fi
apply_changes
printf '%s\n' 'Installed SDDM files. The display manager was not restarted.'
