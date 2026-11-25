#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

name="" title="" work_item="N/A" number=0 json=0
while [ $# -gt 0 ]; do
    case "$1" in
        --name) name="$2"; shift 2 ;;
        --title) title="$2"; shift 2 ;;
        --work-item) work_item="$2"; shift 2 ;;
        --number) number="$2"; shift 2 ;;
        --json) json=1; shift ;;
        *) fail "Opcion desconocida: $1" ;;
    esac
done
[ -n "$name" ] || fail "Uso: new-feature.sh --name <nombre-corto> [--title <titulo>] [--work-item <id>] [--number N] [--json]"
[ -n "$title" ] || title="$name"

root="$(adeva_root)"
specs_dir="$root/specs"
mkdir -p "$specs_dir"

slug="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
[ -n "$slug" ] || fail "El nombre corto no contiene caracteres validos (a-z, 0-9)."

if [ "$number" -le 0 ]; then
    max=0
    for d in "$specs_dir"/[0-9][0-9][0-9]-*/; do
        [ -d "$d" ] || continue
        n=$((10#$(basename "$d" | cut -c1-3)))
        [ "$n" -gt "$max" ] && max=$n
    done
    number=$((max + 1))
fi

id="$(printf '%03d' "$number")"
feature="$id-$slug"
feature_dir="$specs_dir/$feature"
[ ! -e "$feature_dir" ] || fail "Ya existe la spec $feature."
mkdir -p "$feature_dir"

today="$(date +%Y-%m-%d)"
spec_file="$feature_dir/spec.md"
cp "$root/.adeva/templates/spec.md" "$spec_file"
replace_heading "$spec_file" "[SPEC-$id] $title"
wi_escaped="$(printf '%s' "$work_item" | sed 's/[&\\/]/\\&/g')"
sed -e "s/<ID en Jira \/ Azure DevOps \/ GitHub o N\/A>/$wi_escaped/" \
    -e "s/| \*\*Creada\*\* | <AAAA-MM-DD> |/| **Creada** | $today |/" "$spec_file" > "$spec_file.tmp" && mv "$spec_file.tmp" "$spec_file"

registry="$specs_dir/README.md"
if [ -f "$registry" ]; then
    row="| [SPEC-$id]($feature/spec.md) | $title | $work_item | 2. Spec | Borrador | $today |"
    ADEVA_ROW="$row" awk '
        !done && seen && $0 !~ /^\|/ { print ENVIRON["ADEVA_ROW"]; done = 1 }
        { print }
        /^\| :---/ { seen = 1 }
        END { if (seen && !done) print ENVIRON["ADEVA_ROW"] }
    ' "$registry" > "$registry.tmp" && mv "$registry.tmp" "$registry"
fi

set_current_feature "$root" "$feature"

if [ "$json" -eq 1 ]; then
    printf '{"FEATURE":"%s","SPEC_ID":"SPEC-%s","FEATURE_DIR":"%s","SPEC_FILE":"%s"}\n' \
        "$feature" "$id" "$(json_escape "$feature_dir")" "$(json_escape "$spec_file")"
else
    printf 'FEATURE: %s\nSPEC_ID: SPEC-%s\nFEATURE_DIR: %s\nSPEC_FILE: %s\n' "$feature" "$id" "$feature_dir" "$spec_file"
fi
