fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

resolve_adb() {
    if [[ -z "$adb_bin" ]]; then
        if [[ -n "${WSL_DISTRO_NAME:-}" ]] && command -v adb.exe >/dev/null 2>&1; then
            adb_bin=adb.exe
        elif command -v adb >/dev/null 2>&1; then
            adb_bin=adb
        else
            adb_bin=adb.exe
        fi
    fi
    adb_bin=$(command -v -- "$adb_bin") || fail 'Specify an installed ADB executable.'
}

list_devices() {
    local output
    output=$("$adb_bin" devices -l) || fail 'ADB could not list devices.'
    printf '%s\n' "$output" | tr -d '\r' | awk '
        /^List of devices attached/ { listed = 1; next }
        listed && $2 ~ /^(device|unauthorized|offline|recovery|sideload|bootloader|no)$/ { print }
    '
}

validate_serial() {
    [[ "$serial" =~ ^[[:alnum:]][[:alnum:]._+-]*$ ]] || fail 'Select a USB device serial.'
    case "$serial" in
        emulator-* | *._adb-*) fail 'Select a USB phone.' ;;
    esac
}

select_device() {
    local devices=$1
    shift
    validate_serial
    local entry state path
    entry=$(awk -v serial="$serial" '$1 == serial { print; count++ } END { if (count != 1) exit 1 }' <<<"$devices") ||
        fail 'The selected serial must appear exactly once.'
    state=$(awk '{print $2}' <<<"$entry")
    local expected
    for expected in "$@"; do
        [[ "$state" != "$expected" ]] || break
    done
    [[ "$state" == "$expected" ]] || fail "The selected phone reports ADB state $state."

    if [[ " $entry " == *' usb:'* ]]; then
        return
    fi
    path=$("$adb_bin" -s "$serial" get-devpath | tr -d '\r') ||
        fail 'ADB could not check the selected transport.'
    case "$path" in
        usb:*) return ;;
        '' | unknown)
            [[ "$confirm_usb" == 1 ]] || fail 'Confirm the selected phone is attached by USB.'
            ;;
        *) fail 'ADB reports a different transport.' ;;
    esac
}

phone() {
    "$adb_bin" -s "$serial" shell -n -T "$1" | tr -d '\r'
}

property() {
    local value
    value=$(phone "getprop $1") || fail "ADB could not read $1."
    [[ "$value" != *[[:cntrl:]]* ]] ||
        fail "ADB returned an invalid value for $1."
    printf '%s' "$value"
}
