#!/usr/bin/env bash

shopt -s nullglob dotglob

add_row() {
    [[ $2 != *[$'\n\x1f']* ]] || return 0
    printf '%s\0info\x1f%s%s\n' "$1" "$2" "${3-}"
}

set_screen() {
    printf '\0data\x1f%s\n\0message\x1f%s\n\0no-custom\x1f%s\n' "$1" "$2" "${3:-false}"
}

add_folder_picker() {
    add_row 'Pick another folder' locations $'\x1fpermanent\x1ftrue'
}

escape_message() {
    local text=$1
    text=${text//&/\&amp;}
    text=${text//</\&lt;}
    printf '%s' "${text//>/\&gt;}"
}

show_locations() {
    set_screen locations "${1:-Pick a folder}"
    add_row "Home ($HOME)" "search:$HOME"
    add_row /etc search:/etc
    add_row /usr/lib search:/usr/lib
    [[ ! -d /usr/lib64 ]] || add_row /usr/lib64 search:/usr/lib64
    add_row 'Browse folders from /' browse:/
}

browse_folder() {
    local folder=$1 child parent
    set_screen "browse:$folder" "$(escape_message "$folder")"
    add_row 'Search here' "search:$folder"
    add_row 'Pick another folder' locations
    if [[ $folder != / ]]; then
        parent=${folder%/*}
        add_row '.. (parent folder)' "browse:${parent:-/}"
    fi
    for child in "${folder%/}"/*/; do
        child=${child%/}
        add_row "${child##*/}/" "browse:$child"
    done
}

find_files() {
    local folder=$1 limit=$2 query=$3
    fd -HIiF --full-path --type f --type l --one-file-system --print0 --strip-cwd-prefix=always \
        --base-directory "$folder" --max-results "$limit" -- "$query" 2>/dev/null
}

show_live_search() {
    local folder=$1 file limit=100000
    local -a files
    if [[ ! -d $folder || ! -x $folder || ! -r $folder ]]; then
        show_locations 'Cannot read folder'
        return
    elif ! command -v fd >/dev/null; then
        show_locations 'fd is not installed'
        return
    fi

    mapfile -d '' -t files < <(find_files "$folder" "$((limit + 1))" '')
    if ((${#files[@]} > limit)); then
        submit_search "$folder" ''
        return
    fi

    set_screen "live:$folder" "$(escape_message "$folder")" true
    add_row 'Search' '' $'\x1fpermanent\x1ftrue\x1fnonselectable\x1ftrue'
    add_folder_picker
    for file in "${files[@]}"; do
        [[ $file != *$'\n'* ]] || continue
        printf '%s\n' "$file"
    done
}

submit_search() {
    local folder=$1 query=$2 file count message limit=300
    local -a files=()
    if [[ -n $query ]]; then
        mapfile -d '' -t files < <(find_files "$folder" "$((limit + 1))" "$query")
    fi
    count=${#files[@]}
    message="$(escape_message "$folder") · Enter to search"
    if [[ -n $query ]]; then
        if ((count > limit)); then
            message="$message · $limit+ matches"
        else
            message="$message · $count matches"
        fi
    fi

    set_screen "search:$folder" "$message"
    add_row 'Search' submit $'\x1fpermanent\x1ftrue'
    add_folder_picker
    for file in "${files[@]:0:limit}"; do
        [[ $file != *$'\n'* ]] || continue
        printf '%s\n' "$file"
    done
}

open_file() {
    local file=${1%/}/$2
    [[ -e $file ]] || return 0
    xdg-open "$file" </dev/null >/dev/null 2>&1 &
}

case ${ROFI_RETV:-0} in
    0)
        printf '\0prompt\x1fFiles\n'
        show_locations
        ;;
    1)
        case ${ROFI_INFO-} in
            locations) show_locations ;;
            browse:*) browse_folder "${ROFI_INFO#browse:}" ;;
            search:*) show_live_search "${ROFI_INFO#search:}" ;;
            submit) submit_search "${ROFI_DATA#search:}" "${ROFI_INPUT-}" ;;
            '')
                case ${ROFI_DATA-} in
                    live:*|search:*) open_file "${ROFI_DATA#*:}" "${1-}" ;;
                esac
                ;;
        esac
        ;;
    2)
        case ${ROFI_DATA-} in
            search:*) submit_search "${ROFI_DATA#search:}" "${1-}" ;;
            *)
                folder=${1-}
                case $folder in
                    '~') folder=$HOME ;;
                    '~/'*) folder=$HOME/${folder:2} ;;
                esac
                if [[ $folder == /* && $folder != *[$'\n\x1f']* ]] && folder=$(realpath -e -- "$folder" 2>/dev/null); then
                    show_live_search "$folder"
                else
                    show_locations 'Folder not found'
                fi
                ;;
        esac
        ;;
esac
