ivy_init_config()
{
    if [[ -z "${IVY_PATH:-}" ]]; then

        if [[ -n "${IVY_REPO:-}" ]]; then
            IVY_PATH="$IVY_REPO"

        elif [[ -d "$HOME/Projects/ivy-repo" ]]; then
            IVY_PATH="$HOME/Projects/ivy-repo/core:$HOME/Projects/ivy-repo/wayland:$HOME/Projects/ivy-repo/extra"

        else
            IVY_PATH="$SCRIPT_DIR/repo"
        fi
    fi

    IVY_ROOT="${IVY_ROOT:-/}"
    IVY_ROOT="${IVY_ROOT%/}"
    IVY_CACHE="${IVY_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/ivypkg}"
    IVY_DB="${IVY_ROOT}/var/db/ivypkg"
    IVY_LFS_REF="${IVY_LFS_REF:-trunk}"
    IVY_BLFS_REF="${IVY_BLFS_REF:-trunk}"
    IVY_STRIP="${IVY_STRIP:-1}"
    IVY_KEEPLOG="${IVY_KEEPLOG:-0}"
    IVY_ALLOW_ROOT="${IVY_ALLOW_ROOT:-0}"
    IVY_CLANG_SET="${IVY_CLANG+1}"
    IVY_LTO_SET="${IVY_LTO+1}"
    IVY_CLANG="${IVY_CLANG:-0}"
    IVY_LTO="${IVY_LTO:-0}"

    export CFLAGS="${CFLAGS:--O2 -march=native -pipe}"
    export CXXFLAGS="${CXXFLAGS:-$CFLAGS}"
    export MAKEFLAGS="${MAKEFLAGS:--j$(nproc)}"
}

WORK_DIR=""

ivy_cleanup()
{
    if [[ -n "$WORK_DIR" && -d "$WORK_DIR" ]]; then
        rm -rf "$WORK_DIR"
    fi
}

ivy_trap_on()  { trap ivy_cleanup EXIT INT TERM; }
ivy_trap_off() { trap '' INT TERM; }

ivy_require_non_root()
{
    if [[ "$EUID" -eq 0 && "$IVY_ALLOW_ROOT" -ne 1 ]]; then
        ivy_die "Jangan jalankan '$1' sebagai root!"
    fi
}

ivy_run_as_root()
{
    local su_cmd=""

    if command -v sudo >/dev/null 2>&1; then
        su_cmd="sudo"

    elif command -v doas >/dev/null 2>&1; then
        su_cmd="doas"

    else
        ivy_die "Tidak menemukan sudo/doas untuk menulis ke ${IVY_ROOT:-/}"
    fi

    ivy_log "Meminta izin root via $su_cmd untuk menulis ke ${IVY_ROOT:-/} ..."

    "$su_cmd" -- env \
        HOME="$HOME" \
        XDG_CACHE_HOME="${XDG_CACHE_HOME:-}" \
        IVY_PATH="$IVY_PATH" \
        IVY_ROOT="${IVY_ROOT:-/}" \
        IVY_CACHE="$IVY_CACHE" \
        IVY_STRIP="$IVY_STRIP" \
        IVY_KEEPLOG="$IVY_KEEPLOG" \
        "$SCRIPT_PATH" "$@"
}
