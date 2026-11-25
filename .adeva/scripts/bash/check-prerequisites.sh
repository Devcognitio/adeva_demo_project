#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require="spec" feature="" template="" json=0
while [ $# -gt 0 ]; do
    case "$1" in
        --require) require="$2"; shift 2 ;;
        --feature) feature="$2"; shift 2 ;;
        --template) template="$2"; shift 2 ;;
        --json) json=1; shift ;;
        *) fail "Opcion desconocida: $1" ;;
    esac
done
case "$require" in none|spec|plan|tasks) ;; *) fail "--require debe ser none, spec, plan o tasks." ;; esac

root="$(adeva_root)"
[ -n "$feature" ] || feature="$(get_current_feature "$root")"
[ -n "$feature" ] || fail "No hay spec activa. Ejecuta adeva-specify o indica --feature NNN-nombre."

feature_dir="$root/specs/$feature"
if [ ! -d "$feature_dir" ]; then
    match="$(ls -d "$root/specs/$feature"*/ 2>/dev/null | head -n 1 || true)"
    [ -n "$match" ] || fail "No existe la spec '$feature' en specs/."
    feature_dir="${match%/}"
    feature="$(basename "$feature_dir")"
fi
set_current_feature "$root" "$feature"

need() { [ -f "$feature_dir/$1" ] || fail "Falta $1 en specs/$feature. Ejecuta primero $2."; }
case "$require" in
    spec) need spec.md adeva-specify ;;
    plan) need spec.md adeva-specify; need plan.md adeva-plan ;;
    tasks) need spec.md adeva-specify; need plan.md adeva-plan; need tasks.md adeva-tasks ;;
esac

template_file=""
if [ -n "$template" ]; then
    tname="${template%.md}.md"
    source_file="$root/.adeva/templates/$tname"
    [ -f "$source_file" ] || fail "No existe la plantilla $tname."
    template_file="$feature_dir/$tname"
    if [ "$tname" = "checklist.md" ]; then
        mkdir -p "$feature_dir/checklists"
        template_file="$feature_dir/checklists/requirements.md"
    fi
    if [ ! -f "$template_file" ]; then
        heading="[SPEC-${feature:0:3}]"
        if [ -f "$feature_dir/spec.md" ]; then
            first="$(head -n 1 "$feature_dir/spec.md" | sed -n 's/^#[[:space:]]*\(\[SPEC-[0-9]\{3\}\].*\)$/\1/p')"
            [ -n "$first" ] && heading="$first"
        fi
        cp "$source_file" "$template_file"
        replace_heading "$template_file" "$heading"
    fi
fi

available=""
for doc in spec.md qa-review.md plan.md tasks.md validation.md changelog.md; do
    [ -f "$feature_dir/$doc" ] && available="$available${available:+,}\"$doc\""
done
context="$root/contexts/SYSTEM_CONTEXT.md"

if [ "$json" -eq 1 ]; then
    ctx_json="null"; [ -f "$context" ] && ctx_json="\"$(json_escape "$context")\""
    tpl_json="null"; [ -n "$template_file" ] && tpl_json="\"$(json_escape "$template_file")\""
    printf '{"PROJECT_ROOT":"%s","FEATURE":"%s","FEATURE_DIR":"%s","CONSTITUTION":"%s","SYSTEM_CONTEXT":%s,"AVAILABLE_DOCS":[%s],"TEMPLATE_FILE":%s}\n' \
        "$(json_escape "$root")" "$feature" "$(json_escape "$feature_dir")" "$(json_escape "$root/.adeva/memory/constitution.md")" \
        "$ctx_json" "$available" "$tpl_json"
else
    printf 'PROJECT_ROOT: %s\nFEATURE: %s\nFEATURE_DIR: %s\nAVAILABLE_DOCS: %s\nTEMPLATE_FILE: %s\n' \
        "$root" "$feature" "$feature_dir" "${available//\"/}" "$template_file"
fi
