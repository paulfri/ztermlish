# ztermlish.plugin.zsh - Termlish translation for zsh
# Translate mixed shell commands + plain English into executable commands

# Configuration
ZTERMLISH_KEYBIND="${ZTERMLISH_KEYBIND:-^P}"  # Ctrl+P by default

# Determine plugin directory
ZTERMLISH_PLUGIN_DIR="${0:A:h}"
ZTERMLISH_BIN_DIR="${ZTERMLISH_PLUGIN_DIR}/../bin"

# Ensure daemon is running (called on plugin load)
ztermlish-ensure-daemon() {
    "$ZTERMLISH_BIN_DIR/ztermlishd" ensure >/dev/null 2>&1 &!
}

# Count newlines in a string
_ztermlish_count_lines() {
    local str="$1"
    local count=0
    local i
    for (( i=0; i<${#str}; i++ )); do
        [[ "${str:$i:1}" == $'\n' ]] && ((count++))
    done
    echo $count
}

# Main translation widget
ztermlish-translate-widget() {
    local original_buffer="$BUFFER"
    local translated=""

    # Skip if buffer is empty
    if [[ -z "${BUFFER// /}" ]]; then
        return
    fi

    # Ensure daemon is running
    "$ZTERMLISH_BIN_DIR/ztermlishd" ensure >/dev/null 2>&1

    # Show "translating..." indicator
    echo >&2
    print -P "%F{8}[ztermlish] Translating...%f" >&2

    # Call translation
    translated=$("$ZTERMLISH_BIN_DIR/ztermlish-translate" "$BUFFER" 2>/dev/null)

    # Move cursor up to overwrite "translating" message
    printf '\e[2A\e[J' >&2

    # Handle translation failure
    if [[ -z "$translated" || "$translated" == "# Error:"* ]]; then
        local error_msg="${translated#\# Error: }"
        [[ -z "$error_msg" ]] && error_msg="Translation failed"
        echo >&2
        print -P "%F{red}[ztermlish] ${error_msg}%f" >&2
        print -P "%F{8}Press any key to dismiss%f" >&2
        read -k 1
        # Clear the message (3 lines: empty + error + dismiss)
        printf '\e[3A\e[J' >&2
        zle -R
        return
    fi

    # Calculate how many lines to clear later
    local translated_lines=$(_ztermlish_count_lines "$translated")
    local total_lines=$((4 + translated_lines))  # separator + command + separator + instructions

    # Show preview with instructions
    echo >&2
    print -P "%F{cyan}─────────────────────────────────────────────────%f" >&2
    print -P "%F{green}${translated}%f" >&2
    print -P "%F{cyan}─────────────────────────────────────────────────%f" >&2
    print -P "%F{8}[Enter] Accept  [Esc] Cancel  [Ctrl+P] Regenerate%f" >&2

    # Confirmation loop
    local key
    while true; do
        read -k 1 key

        case "$key" in
            # Enter - accept translation
            $'\r'|$'\n')
                BUFFER="$translated"
                CURSOR=${#BUFFER}
                # Clear preview
                printf '\e[%dA\e[J' "$total_lines" >&2
                zle -R
                return
                ;;

            # Escape - cancel and restore original
            $'\e')
                # Handle escape sequences (arrow keys, etc.)
                if read -k 1 -t 0.01 _; then
                    read -k 1 -t 0.01 _ 2>/dev/null
                    continue
                fi
                # Pure escape key - cancel
                printf '\e[%dA\e[J' "$total_lines" >&2
                zle -R
                return
                ;;

            # Ctrl+P - regenerate
            $'\x10')
                # Clear current preview
                printf '\e[%dA\e[J' "$total_lines" >&2

                echo >&2
                print -P "%F{yellow}[ztermlish] Regenerating...%f" >&2

                translated=$("$ZTERMLISH_BIN_DIR/ztermlish-translate" "$original_buffer" 2>/dev/null)

                # Clear regenerating message
                printf '\e[2A\e[J' >&2

                if [[ -n "$translated" && "$translated" != "# Error:"* ]]; then
                    translated_lines=$(_ztermlish_count_lines "$translated")
                    total_lines=$((4 + translated_lines))

                    echo >&2
                    print -P "%F{cyan}─────────────────────────────────────────────────%f" >&2
                    print -P "%F{green}${translated}%f" >&2
                    print -P "%F{cyan}─────────────────────────────────────────────────%f" >&2
                    print -P "%F{8}[Enter] Accept  [Esc] Cancel  [Ctrl+P] Regenerate%f" >&2
                else
                    total_lines=3
                    echo >&2
                    print -P "%F{red}[ztermlish] Regeneration failed%f" >&2
                    print -P "%F{8}[Enter/Esc] Dismiss%f" >&2
                fi
                ;;

            # Ignore other keys
            *)
                ;;
        esac
    done
}

# Register widget
zle -N ztermlish-translate-widget

# Bind key
bindkey "$ZTERMLISH_KEYBIND" ztermlish-translate-widget

# Cleanup function for shell exit
_ztermlish_cleanup() {
    # Stop daemon on shell exit (optional - comment out to keep daemon running)
    # "$ZTERMLISH_BIN_DIR/ztermlishd" stop >/dev/null 2>&1
    :
}

# Check daemon status on startup
_ztermlish_startup_check() {
    if ! "$ZTERMLISH_BIN_DIR/ztermlishd" status >/dev/null 2>&1; then
        ztermlish-ensure-daemon
    fi
}

# Run startup check
_ztermlish_startup_check

# Print load message (can be disabled with ZTERMLISH_QUIET=1)
if [[ -z "$ZTERMLISH_QUIET" ]]; then
    print -P "%F{cyan}ztermlish%f loaded. Press %F{green}Ctrl+P%f to translate."
fi
