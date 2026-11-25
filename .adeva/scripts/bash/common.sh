#!/usr/bin/env bash
set -euo pipefail

fail() { echo "ERROR: $*" >&2; exit 1; }

adeva_root() {
    local dir
    dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    while [ "$dir" != "/" ] && [ -n "$dir" ]; do
        if [ -d "$dir/.adeva/memory" ]; then echo "$dir"; return 0; fi
        dir="$(dirname "$dir")"
    done
    fail "No se encontro la carpeta .adeva. Ejecuta install.sh en el proyecto."
}

json_escape() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    printf '%s' "$s"
}

get_current_feature() {
    local state="$1/.adeva/feature.json"
    [ -f "$state" ] || return 0
    sed -n 's/.*"feature"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$state" | head -n 1
}

set_current_feature() {
    printf '{\n    "feature": "%s",\n    "updated": "%s"\n}\n' "$(json_escape "$2")" "$(date +%Y-%m-%d)" > "$1/.adeva/feature.json"
}

replace_heading() {
    local file="$1"
    ADEVA_HEADING="$2" awk '{
        while (match($0, /\[SPEC-NNN\] <[^>]*>/)) {
            $0 = substr($0, 1, RSTART - 1) ENVIRON["ADEVA_HEADING"] substr($0, RSTART + RLENGTH)
        }
        print
    }' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
}
