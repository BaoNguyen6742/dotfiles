#!/usr/bin/env bash
set -euo pipefail

repo=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
checkout=$work/checkout
mkdir -- "$checkout"
cp -R -- "$repo/scripts" "$repo/system-packages" "$checkout/"
installer=$checkout/scripts/install-system.sh
theme_name=sugar-candy-dotfiles
source_theme=$checkout/system-packages/sddm/usr/local/share/sddm/themes/$theme_name
main_config=/etc/sddm.conf
config=/etc/sddm.conf.d/90-dotfiles.conf
theme=/usr/local/share/sddm/themes/$theme_name
state=/var/lib/dotfiles/sddm

run_installer() {
    bash "$installer" "$1" sddm --root "$test_root" "${@:2}"
}

expect_failure() {
    local message=$1 output
    shift
    if output=$(run_installer "$@" 2>&1); then
        printf 'Expected failure from %s\n' "$*" >&2
        exit 1
    fi
    if ! grep -Fq -- "$message" <<< "$output"; then
        printf 'Expected %s; got:\n%s\n' "$message" "$output" >&2
        exit 1
    fi
}

install_update_remove() {
    test_root=$work/lifecycle
    mkdir -p -- "$test_root${config%/*}"
    printf '[Users]\nRememberLastUser=false\n' > "$test_root$main_config"
    cp -- "$test_root$main_config" "$work/main.conf"
    run_installer preview
    [[ ! -e $test_root$config && ! -e $test_root$theme && ! -e $test_root$state ]]
    run_installer install
    cmp -- "$work/main.conf" "$test_root$main_config"
    cmp -- "$source_theme/Main.qml" "$test_root$theme/Main.qml"
    [[ ! -L $test_root$config && ! -L $test_root$theme ]]
    run_installer install | grep -F 'already up to date'

    cp -- "$test_root$theme/Main.qml" "$work/first.qml"
    printf '\n' >> "$source_theme/Main.qml"
    rm -- "$source_theme/Assets/User.svgz"
    cmp -- "$work/first.qml" "$test_root$theme/Main.qml"

    mkdir -- "$work/bin"
    cat > "$work/bin/mv" <<'SCRIPT'
#!/usr/bin/env bash
if [[ $3 == */.dotfiles-sddm.*/new && $4 == "$FAIL_CONFIG" ]]; then
    printf '%s\n' 'Simulated config move failure' >&2
    exit 1
fi
exec "$REAL_MV" "$@"
SCRIPT
    chmod +x -- "$work/bin/mv"
    REAL_MV=$(command -v mv) FAIL_CONFIG=$test_root$config PATH=$work/bin:$PATH \
        expect_failure 'Simulated config move failure' install
    cmp -- "$work/first.qml" "$test_root$theme/Main.qml"
    test -f "$test_root$theme/Assets/User.svgz"

    run_installer install
    cmp -- "$source_theme/Main.qml" "$test_root$theme/Main.qml"
    [[ ! -e $test_root$theme/Assets/User.svgz ]]
    run_installer uninstall
    [[ ! -e $test_root$config && ! -e $test_root$theme && ! -e $test_root$state ]]
    cmp -- "$work/main.conf" "$test_root$main_config"
    run_installer uninstall
}

preserve_other_configs() {
    test_root=$work/other-configs
    local alt_config=/etc/sddm.conf.d/85-custom.conf
    local alt_theme_parent=/opt/themes
    local alt_theme=$alt_theme_parent/$theme_name
    local -a paths=(--config "$alt_config" --theme-dir "$alt_theme_parent")
    mkdir -p -- "$test_root${alt_config%/*}"
    local previous_config=$work/previous.conf
    printf '[Theme]\nCurrent=previous\n' > "$previous_config"
    cp -- "$previous_config" "$test_root$alt_config"
    chmod 640 -- "$test_root$alt_config"
    expect_failure 'Config exists:' install "${paths[@]}"
    printf '[Theme]\nCurrent=overrides\n' > "$test_root$main_config"
    expect_failure 'Conflicting SDDM setting:' install "${paths[@]}" --replace-config
    [[ ! -e $test_root$state && ! -e $test_root$alt_theme ]]
    cmp -- "$previous_config" "$test_root$alt_config"

    rm -- "$test_root$main_config"
    ln -s -- "$previous_config" "$test_root$main_config"
    expect_failure 'Symlink at' install "${paths[@]}" --replace-config
    rm -- "$test_root$main_config"
    run_installer install "${paths[@]}" --replace-config
    grep -Fxq 'ThemeDir=/opt/themes' "$test_root$alt_config"
    cp -- "$test_root$alt_theme/Main.qml" "$work/installed.qml"
    printf '\n' >> "$test_root$alt_theme/Main.qml"
    expect_failure 'Installed files have changed' install "${paths[@]}"
    expect_failure 'Installed files have changed' uninstall "${paths[@]}"
    [[ -f $test_root$alt_config ]]
    cp -- "$work/installed.qml" "$test_root$alt_theme/Main.qml"
    run_installer uninstall "${paths[@]}"
    cmp -- "$previous_config" "$test_root$alt_config"
    [[ $(stat -c '%a' -- "$test_root$alt_config") == 640 ]]
    [[ ! -e $test_root$alt_theme && ! -e $test_root$state ]]
}

install_update_remove
preserve_other_configs
printf '%s\n' 'SDDM installer checks passed.'
