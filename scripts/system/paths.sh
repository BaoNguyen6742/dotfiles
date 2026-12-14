check_absolute_path() {
    local path=$1
    [[ $path =~ ^(/[a-zA-Z0-9._-]+)+$ ]] || fail "Expected a plain absolute path: $path"
    case $path/ in
        */./*|*/../*) fail "Path must not contain . or ..: $path" ;;
    esac
}

check_separate_paths() {
    local first=$1 second=$2
    [[ $first != "$second" && $first != "$second/"* && $second != "$first/"* ]] ||
        fail "Destinations overlap: $first and $second"
}

check_target_path() {
    local path=$1 parent=${1%/*} owner mode
    [[ ! -L $path ]] || fail "Symlink at $path; remove old Stow links before installing."
    while [[ -n $parent && $parent != "${root%/}" ]]; do
        [[ ! -L $parent ]] || fail "Symlink in destination path: $parent"
        [[ ! -e $parent || -d $parent ]] || fail "Not a directory: $parent"
        if [[ $root == / && -d $parent ]]; then
            read -r owner mode < <(stat -c '%u %a' -- "$parent")
            [[ $owner == 0 ]] && (( (8#$mode & 0022) == 0 )) || fail "Not a root-controlled directory: $parent"
        fi
        parent=${parent%/*}
    done
}

check_tree() {
    local dir=$1 unusual
    [[ -d $dir && ! -L $dir ]] || fail "Not a regular directory: $dir"
    unusual=$(find "$dir" ! -type f ! -type d -print -quit) || fail "Cannot inspect: $dir"
    [[ -z $unusual ]] || fail "Unexpected file type: $unusual"
}

signatures() {
    local config_file=$1 theme_dir=$2 entry
    stat -c '%a %u %g' -- "$config_file" || return 1
    sha256sum < "$config_file" || return 1
    (
        cd -- "$theme_dir" || exit 1
        find . -print0 | sort -z | while IFS= read -r -d '' entry; do
            printf '%s\0' "$entry"
            stat -c '%F %a %u %g' -- "$entry" || exit 1
            if [[ -f $entry ]]; then
                sha256sum < "$entry" || exit 1
            fi
        done
    ) | sha256sum
}
