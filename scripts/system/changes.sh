start_changes() {
    targets=("$@")
    stages=() replacements=() started=()
    committed=false
    if [[ $action == uninstall ]]; then
        change_order=(0 1 2)
    else
        change_order=(1 0 2)
    fi
    trap finish_changes EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    local target stage
    for target in "${targets[@]}"; do
        stage=$(mktemp -d -- "${target%/*}/.dotfiles-sddm.XXXXXX")
        stages+=("$stage")
    done
}

apply_changes() {
    local index target stage
    for index in "${change_order[@]}"; do
        target=${targets[index]}
        stage=${stages[index]}
        if [[ -e $stage/new ]]; then replacements[index]=true; fi
        started[index]=true
        if [[ -e $target ]]; then mv -T -- "$target" "$stage/old"; fi
        if [[ -e $stage/new ]]; then mv -T -- "$stage/new" "$target"; fi
    done
    committed=true
}

finish_changes() {
    local result=$? index pos target stage
    local keep_stages=false
    trap '' INT TERM
    if ! $committed; then
        for (( pos=${#change_order[@]}-1; pos>=0; pos-- )); do
            index=${change_order[pos]}
            target=${targets[index]}
            [[ ${started[index]:-false} == true ]] || continue
            stage=${stages[index]}
            if [[ ${replacements[index]:-false} == true && ! -e $stage/new ]] &&
                ! mv -T -- "$target" "$stage/new"; then
                keep_stages=true
                continue
            fi
            if [[ -e $stage/old ]] && ! mv -T -- "$stage/old" "$target"; then
                keep_stages=true
            fi
        done
    fi
    if $keep_stages; then
        printf 'Could not fully restore the install. Retained working directories:\n' >&2
        printf '  %s\n' "${stages[@]}" >&2
        exit 1
    fi
    for stage in "${stages[@]}"; do
        rm -rf -- "$stage" || result=1
    done
    exit "$result"
}
