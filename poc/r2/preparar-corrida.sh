#!/usr/bin/env bash
# Prepara una corrida aislada de la ronda 2 (lo ejecuta el orquestador, nunca el ejecutor).
# Uso: preparar-corrida.sh <vN> <n-corrida> <dir-base> [repo]
#   - Activa la rama poc-heal-r2-<vN> en el repo (el frontend servido la refleja).
#   - Instala la build release arm64 de esa rama en el emulador.
#   - Crea <dir-base>/r2-<n>-<vN>/ejecucion: repo git de un solo commit (rama poc-heal-main)
#     con solo el plan, el flujo, el protocolo y el guard. Sin historial ni código de la app.
#   - Crea <dir-base>/r2-<n>-<vN>/evidencia y limpia .playwright-mcp/ del repo.
set -euo pipefail
V="${1:?vN}"; N="${2:?n}"; BASE="${3:?dir-base}"
REPO="${4:-$(git rev-parse --show-toplevel)}"
BRANCH="poc-heal-r2-$V"
RUN="$BASE/r2-$N-$V"

export JAVA_HOME=/opt/homebrew/opt/openjdk@17
export ANDROID_HOME=/opt/homebrew/share/android-commandlinetools
export PATH=$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH

[ -z "$(git -C "$REPO" status --porcelain --untracked-files=no)" ] || { echo "repo con cambios sin commit" >&2; exit 1; }
[ ! -e "$RUN" ] || { echo "ya existe $RUN" >&2; exit 1; }

git -C "$REPO" checkout -q "$BRANCH"
rm -rf "$REPO/.playwright-mcp"

(cd "$REPO/mobile/android" && ./gradlew app:installRelease -PreactNativeArchitectures=arm64-v8a -q) \
  > "$BASE/build-r2-$N-$V.log" 2>&1 || { echo "falló la build, ver $BASE/build-r2-$N-$V.log" >&2; exit 1; }

mkdir -p "$RUN/ejecucion" "$RUN/evidencia"
for f in poc/r2/PROTOCOLO.md poc/web/TC-BASE-01.plan.md poc/mobile/flows/registro-base.yaml poc/check-heal-scope.sh; do
  mkdir -p "$RUN/ejecucion/$(dirname "$f")"
  git -C "$REPO" show "$BRANCH:$f" > "$RUN/ejecucion/$f"
done
chmod +x "$RUN/ejecucion/poc/check-heal-scope.sh"
git -C "$RUN/ejecucion" init -q -b poc-heal-main
git -C "$RUN/ejecucion" add -A
git -C "$RUN/ejecucion" -c user.name=poc -c user.email=poc@localhost commit -q -m "base"

echo "ejecucion: $RUN/ejecucion"
echo "evidencia: $RUN/evidencia"
