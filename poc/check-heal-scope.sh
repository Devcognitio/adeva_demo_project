#!/usr/bin/env bash
# Verifica que un cambio de healing no tocó lo que se espera.
# Uso: poc/check-heal-scope.sh <ref-base> [ref-cambio]   (ref-cambio por defecto: working tree)
# Falla si en poc/ cambió una fila ESPERADO/PRECONDICIÓN del plan web
# o una línea assert* de un flujo Maestro.
set -euo pipefail
BASE="${1:?uso: $0 <ref-base> [ref-cambio]}"
TARGET="${2:-}"
DIFF=$(git diff -U0 "$BASE" ${TARGET:+"$TARGET"} -- poc/web poc/mobile | grep -E '^[+-]' | grep -vE '^(\+\+\+|---) ' || true)
VIOL=$(printf '%s\n' "$DIFF" | grep -E '\| *(ESPERADO|PRECONDICIÓN) *\||^[+-] *- *assert' || true)
if [ -n "$VIOL" ]; then
  echo "blocked_heal_scope: el cambio toca resultados esperados, precondiciones o aserciones:"
  printf '%s\n' "$VIOL"
  exit 1
fi
echo "OK: el cambio solo toca pasos de acción / selectores."
