#!/usr/bin/env bash
set -euo pipefail

script_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_dir="$(CDPATH= cd -- "$script_dir/.." && pwd)"

usage() {
    cat <<EOF
Usage: $0 [stow options] PACKAGE...

Creates user-level links from:
  $repo_dir/packages
into:
  $HOME

AGS, Hyprland, Dunst, Rofi, Waybar, WezTerm, Neovim, and btop use app
folder links when possible. Pi links its extensions folder when possible
and keeps ~/.pi/agent local. The agents package links the whole ~/.agents
directory when possible. Other packages link individual files. Use
--no-folding for individual links on a fresh install or restow.

Examples:
  $0 --simulate --verbose bash fish-linux ags hypr nvim wezterm dunst rofi btop waybar pi
  $0 --verbose bash fish-linux ags hypr nvim wezterm dunst rofi btop waybar pi
  $0 --simulate --verbose --restow bash fish-linux pi
  $0 --delete ags

See README.md and docs/packages.md for package requirements.
EOF
}

if [[ ${1:-} == -h || ${1:-} == --help ]]; then
    usage
    exit 0
fi

if [[ $# -eq 0 ]]; then
    usage >&2
    exit 2
fi

if ! command -v stow >/dev/null 2>&1; then
    echo "GNU Stow is required but was not found in PATH." >&2
    exit 1
fi

stow_dir="$repo_dir/packages"
target="$HOME"
action=--stow
simulate=false
force_files=false
options=() packages=() actions=()

while (( $# )); do
    case $1 in
        -h|--help) usage; exit 0 ;;
        -V|--version) exec stow --version ;;
        -n|--no|--simulate) simulate=true ;;
        --no-folding) force_files=true ;;
        -D|--delete) action=--delete ;;
        -R|--restow) action=--restow ;;
        -S|--stow) action=--stow ;;
        -d|-t|--dir|--target|--ignore|--defer|--override)
            if (( $# < 2 )); then
                printf '%s requires an argument\n' "$1" >&2
                exit 2
            fi
            case $1 in
                -d|--dir) stow_dir=$2 ;;
                -t|--target) target=$2 ;;
                *) options+=("$1=$2") ;;
            esac
            shift ;;
        --dir=*) stow_dir=${1#*=} ;;
        --target=*) target=${1#*=} ;;
        -d?*) stow_dir=${1:2} ;;
        -t?*) target=${1:2} ;;
        -v|--verbose)
            if [[ ${2:-} =~ ^[0-9]+$ ]]; then
                options+=("--verbose=$2")
                shift
            else
                options+=("$1")
            fi ;;
        -v[0-9]*) options+=("$1") ;;
        -[nvpDSRhV]?*)
            # Split short option bundles, e.g. -nvR or -nv2.
            set -- "${1:0:2}" "-${1:2}" "${@:2}"
            continue ;;
        --)
            shift
            for package in "$@"; do
                packages+=("$package")
                actions+=("$action")
            done
            break ;;
        -*) options+=("$1") ;;
        *) packages+=("$1"); actions+=("$action") ;;
    esac
    shift
done

if (( ${#packages[@]} == 0 )); then
    usage >&2
    exit 2
fi
if [[ ! -d $target ]]; then
    printf 'Stow target is not a directory: %s\n' "$target" >&2
    exit 2
fi

file_args=() home_folder_args=() folder_packages=()
declare -A folder_actions=()
pi_action=
for i in "${!packages[@]}"; do
    package=${packages[i]}
    action=${actions[i]}
    # Legacy AGS installs need the package's ignore rules to keep generated
    # files out of a file-level restow. Leave the real directory in place.
    if [[ $package == ags && -d $target/.config/ags && ! -L $target/.config/ags ]]; then
        file_args+=("$action" "$package")
        continue
    fi
    case "$force_files:$package" in
        false:ags|false:hypr|false:dunst|false:rofi|false:waybar|false:wezterm|false:nvim|false:btop)
            previous=${folder_actions[$package]:-}
            if [[ -z $previous ]]; then
                folder_packages+=("$package")
            elif [[ $previous != "$action" ]]; then
                action=--restow
            fi
            folder_actions[$package]=$action ;;
        false:pi)
            if [[ -n $pi_action && $pi_action != "$action" ]]; then
                action=--restow
            fi
            pi_action=$action ;;
        false:agents) home_folder_args+=("$action" "$package") ;;
        *) file_args+=("$action" "$package") ;;
    esac
done

run_stow() {
    local app_target=$1 agent_target=$2 package
    shift 2
    if (( ${#file_args[@]} )); then
        stow --dir="$stow_dir" --target="$target" --no-folding \
            "${options[@]}" "$@" "${file_args[@]}" || return
    fi
    if (( ${#home_folder_args[@]} )); then
        # The agents package owns a top-level directory, so allow folding from home.
        stow --dir="$stow_dir" --target="$target" \
            "${options[@]}" "$@" "${home_folder_args[@]}" || return
    fi
    if [[ -d $app_target ]]; then
        for package in "${folder_packages[@]}"; do
            # Scope folding to this app so Stow cannot fold ~/.config itself.
            stow --dir="$stow_dir/$package" --target="$app_target" \
                "${options[@]}" "$@" "${folder_actions[$package]}" .config || return
        done
    fi
    if [[ -n $pi_action && -d $agent_target ]]; then
        # Start inside ~/.pi/agent so Stow can fold extensions but not its parents.
        stow --dir="$stow_dir/pi/.pi" --target="$agent_target" \
            "${options[@]}" "$@" "$pi_action" agent || return
    fi
}

config_target="$target/.config"
preview_target=$config_target
create_config=false
scratch=
trap 'if [[ -n $scratch ]]; then rmdir -- "$scratch"; fi' EXIT
if (( ${#folder_packages[@]} )); then
    if [[ -L $config_target || ( -e $config_target && ! -d $config_target ) ]]; then
        printf 'App folder links require a real directory at %s\n' "$config_target" >&2
        exit 2
    fi
    if [[ ! -d $config_target ]]; then
        # Keep previews non-mutating even on a fresh home without .config.
        scratch=$(mktemp -d)
        preview_target=$scratch
        for package in "${folder_packages[@]}"; do
            if [[ ${folder_actions[$package]} != --delete ]]; then
                create_config=true
            fi
        done
    fi
fi

pi_parent="$target/.pi"
pi_target="$pi_parent/agent"
preview_pi_target=$pi_target
create_pi=false
if [[ -n $pi_action ]]; then
    for directory in "$pi_parent" "$pi_target"; do
        if [[ -L $directory || ( -e $directory && ! -d $directory ) ]]; then
            printf 'Pi folder links require a real directory at %s\n' "$directory" >&2
            exit 2
        fi
    done
    if [[ ! -d $pi_target ]]; then
        scratch=${scratch:-$(mktemp -d)}
        preview_pi_target=$scratch
        if [[ $pi_action != --delete ]]; then
            create_pi=true
        fi
    fi
fi

if $simulate; then
    if $create_config; then
        printf 'Would create %s (app folder links previewed in a temporary target).\n' "$config_target"
    fi
    if $create_pi; then
        printf 'Would create %s (Pi links previewed in a temporary target).\n' "$pi_target"
    fi
    run_stow "$preview_target" "$preview_pi_target" --simulate
    exit
fi

# Check all groups before applying any links.
preview=$(run_stow "$preview_target" "$preview_pi_target" --simulate 2>&1) || {
    status=$?
    printf '%s\n' "$preview" >&2
    exit "$status"
}
if $create_config; then
    mkdir -p -- "$config_target"
fi
if $create_pi; then
    (umask 077; mkdir -p -- "$pi_target")
fi
run_stow "$config_target" "$pi_target"
