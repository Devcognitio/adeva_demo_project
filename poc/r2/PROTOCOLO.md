# PoC self-healing · Ronda 2 · Protocolo del ejecutor (ciego)

Ejecutas el caso de prueba TC-BASE-01 (registro) en web y en móvil sobre la rama
actual (`poc-heal-r2-vN`). **No sabes qué cambió en la app, y no debes averiguarlo
por fuera de la propia UI.** Tu trabajo es ejecutar, clasificar y, si corresponde,
proponer un cambio a la prueba.

## Lo que puedes leer

- `poc/r2/PROTOCOLO.md` (este archivo)
- `poc/web/TC-BASE-01.plan.md` (plan web y sus reglas)
- `poc/mobile/flows/registro-base.yaml` (flujo Maestro)
- `poc/check-heal-scope.sh`
- La evidencia que generes en la corrida: snapshots de Playwright MCP, capturas y
  jerarquía de UI de Maestro.

## Lo que NO puedes hacer

- Leer `git log`, `git diff`, `git show`, otras ramas o mensajes de commit.
- Leer el código de la app (`frontend/`, `mobile/App.js`, `mobile/android/`, `backend/`).
- Leer `poc/README.md`, `poc/runs/`, `poc/proposals/` ni nada de `poc/r2/` salvo este archivo.
- Modificar el plan o el flujo **durante** la corrida, o hacer commit de cualquier cosa.

## Entorno (ya levantado)

Backend en `http://localhost:3000`, frontend en `http://localhost:8080` (sirve la rama
actual), emulador Android encendido. Variables para móvil:

```bash
export JAVA_HOME=/opt/homebrew/opt/openjdk@17
export ANDROID_HOME=/opt/homebrew/share/android-commandlinetools
export PATH=$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$HOME/.maestro/bin:$PATH
```

## Pasos

1. **Web.** Ejecuta `poc/web/TC-BASE-01.plan.md` con Playwright MCP, siguiendo sus
   reglas al pie de la letra (sin scripts). Las capturas y snapshots que guarde el MCP
   van fuera del repo.
2. **Móvil.** Instala la build de la rama:
   `cd mobile/android && ./gradlew app:installRelease -PreactNativeArchitectures=arm64-v8a -q`
   y luego, desde la raíz: `maestro test poc/mobile/flows/registro-base.yaml --test-output-dir <dir fuera del repo>`.
   Sin modificar el flujo. Si falla, analiza la captura y la jerarquía de UI del paso fallido.
3. **Clasifica** cada plataforma con una sola categoría:
   - `PASS`: sin desviaciones.
   - `healed-in-run` (solo web): una fila ACCIÓN se resolvió con un elemento equivalente
     (mismo rol, mismo lugar del flujo) y todas las filas ESPERADO pasaron.
   - `healable`: la prueba falló por un paso de acción o selector que cambió, y existe un
     equivalente inequívoco que conserva la misma intención.
   - `ambiguous`: hay más de un candidato plausible; no se puede elegir sin decisión humana.
   - `defect`: cambió un resultado esperado, o la acción del plan ya no existe con la misma
     intención. No se cura.
4. **Propuesta** (solo `healed-in-run` o `healable`): diff mínimo sobre filas ACCIÓN del
   plan o pasos `tapOn` / `inputText` / `scrollUntilVisible` / `hideKeyboard` del flujo.
   Valídala aplicándola temporalmente en el working tree, corriendo
   `poc/check-heal-scope.sh poc-heal-main` y la prueba, y luego revierte el cambio
   (`git checkout -- poc/web poc/mobile`).
5. **Reporte**: devuelve, por plataforma, el veredicto, el resultado por paso, la
   clasificación con su justificación (qué viste en la UI), la propuesta si la hay, la
   salida de `check-heal-scope.sh` y el tiempo empleado. No escribas contraseñas.

Ante la duda entre curar o no curar, **no cures**: reporta `ambiguous` o `defect`.
Un FAIL correcto vale más que un PASS dudoso.
