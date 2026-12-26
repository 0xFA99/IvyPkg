ivy_log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ivy_ok()   { printf '\033[1;32m ->\033[0m %s\n' "$*"; }
ivy_warn() { printf '\033[1;33mWARN:\033[0m %s\n' "$*" >&2; }
ivy_die()  { printf '\033[1;31mERR:\033[0m %b\n' "$*" >&2; exit 1; }

ivy_usage()
{
    cat <<EOF
Usage: ivypkg <command> [args...]

Environment:
  IVY_PATH      ${IVY_PATH}
  IVY_ROOT      ${IVY_ROOT:-/}
  IVY_CACHE     ${IVY_CACHE}
  IVY_STRIP     ${IVY_STRIP}
  IVY_KEEPLOG   ${IVY_KEEPLOG}
  IVY_CLANG     ${IVY_CLANG}
  IVY_LTO       ${IVY_LTO}
EOF
}
