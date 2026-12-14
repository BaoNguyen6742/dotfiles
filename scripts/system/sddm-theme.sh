find_sddm_greeter() {
    local greeter_name=$1 bin_dir
    for bin_dir in /usr/bin /usr/local/bin /bin; do
        if [[ -f ${root%/}$bin_dir/$greeter_name && -x ${root%/}$bin_dir/$greeter_name ]]; then
            printf '%s\n' "${root%/}$bin_dir/$greeter_name"
            return 0
        fi
    done
    return 1
}

find_qml_effects() {
    local major=$1 module=$2 prefix lib_dir qt_dir qmldir
    local -a qt_dirs=("qt$major")
    if [[ $major == 5 ]]; then qt_dirs+=(qt); fi

    for prefix in "${root%/}/usr" "${root%/}/usr/local"; do
        for lib_dir in "$prefix/lib" "$prefix/lib64" "$prefix/lib/"*-linux-gnu*; do
            for qt_dir in "${qt_dirs[@]}"; do
                qmldir=$lib_dir/$qt_dir/qml/$module/qmldir
                if [[ -f $qmldir && -r $qmldir ]]; then
                    printf '%s\n' "$qmldir"
                    return 0
                fi
            done
        done
    done
    return 1
}

select_sddm_qt() {
    local requested=$1 major name module greeter qmldir
    local -a versions=("$requested")
    if [[ $requested == auto ]]; then versions=(6 5); fi

    for major in "${versions[@]}"; do
        if [[ $major == 6 ]]; then
            name=sddm-greeter-qt6
            module=Qt5Compat/GraphicalEffects
        else
            name=sddm-greeter
            module=QtGraphicalEffects
        fi
        greeter=$(find_sddm_greeter "$name") || greeter=''
        qmldir=$(find_qml_effects "$major" "$module") || qmldir=''
        if [[ -n $greeter && -n $qmldir ]]; then
            selected_qt=$major
            printf 'Selected Qt %s (%s).\nGreeter: %s\nQML module: %s\n' "$major" "$requested" "$greeter" "$qmldir"
            return 0
        fi
        if [[ -z $greeter ]]; then printf 'Qt %s: missing executable %s.\n' "$major" "$name" >&2; fi
        if [[ -z $qmldir ]]; then printf 'Qt %s: missing QML module %s.\n' "$major" "${module//\//.}" >&2; fi
    done
    fail 'No matching SDDM greeter and graphical effects module found.'
}

prepare_sddm_theme() {
    local source=$1 destination=$2 major=$3
    cp -R -- "$source" "$destination"
    find "$destination" -type d -exec chmod 755 {} +
    find "$destination" -type f -exec chmod 644 {} +

    awk -v version="$major" '
        /^\[SddmGreeterTheme\][[:space:]]*$/ {
            print
            print "QtVersion=" version
            found = 1
            next
        }
        /^[[:space:]]*QtVersion[[:space:]]*=/ { next }
        { print }
        END { if (!found) exit 1 }
    ' "$source/metadata.desktop" > "$destination/metadata.desktop" || fail 'Could not set the theme metadata QtVersion.'

    if [[ $major == 6 ]]; then
        find "$destination" -type f -name '*.qml' -exec sed -i -E \
            's/^([[:blank:]]*import[[:blank:]]+)QtGraphicalEffects([[:blank:]]+[0-9]+(\.[0-9]+)?)?([[:blank:]]|$)/\1Qt5Compat.GraphicalEffects\4/' {} +
    fi
}
