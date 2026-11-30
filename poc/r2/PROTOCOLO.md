# PoC self-healing · Ronda 2 · Protocolo del ejecutor (ciego)

Ejecutas el caso de prueba TC-BASE-01 (registro) en web y en móvil. **No sabes qué
cambió en la app, y no debes averiguarlo por fuera de la propia UI.** Tu trabajo es
ejecutar, clasificar y, si corresponde, proponer un cambio a la prueba.

## Tu carpeta de ejecución

Trabajas en la carpeta que te indica el orquestador. Es un repo git con un único commit
(rama `poc-heal-main`) que contiene solo:

- `poc/r2/PROTOCOLO.md` (este archivo)
- `poc/web/TC-BASE-01.plan.md` (plan web y sus reglas)
- `poc/mobile/flows/registro-base.yaml` (flujo Maestro)
- `poc/check-heal-scope.sh`

El orquestador ya dejó la app lista: frontend en `http://localhost:8080`, backend en
`http://localhost:3000` y la build móvil instalada en el emulador Android encendido.

## Reglas

- Lee y escribe **solo** dentro de tu carpeta de ejecución y de la carpeta de evidencia
  que te indique el orquestador. No busques ni abras otros repos o archivos del sistema.
- Todo lo que sabes de la app sale de la UI: snapshots de Playwright MCP, capturas y
  jerarquía de UI de Maestro.
- No modifiques el plan ni el flujo **durante** la corrida. No hagas commits.

Variables para Maestro:

```bash
export JAVA_HOME=/opt/homebrew/opt/openjdk@17
export PATH=$JAVA_HOME/bin:/opt/homebrew/share/android-commandlinetools/platform-tools:$HOME/.maestro/bin:$PATH
```

## Pasos

1. **Web.** Ejecuta `poc/web/TC-BASE-01.plan.md` con Playwright MCP, siguiendo sus
   reglas al pie de la letra (sin scripts).
2. **Móvil.** Desde tu carpeta de ejecución:
   `maestro test poc/mobile/flows/registro-base.yaml --test-output-dir <carpeta de evidencia>/movil`.
   Sin modificar el flujo. Si falla, analiza la captura y la jerarquía de UI del paso fallido.
3. **Clasifica** cada plataforma con una sola categoría:
   - `PASS`: sin desviaciones.
   - `healed-in-run` (solo web): una fila ACCIÓN se resolvió con un elemento equivalente
     según la regla 1 del plan y todas las filas ESPERADO pasaron.
   - `healable`: la prueba falló por un paso de acción o selector que cambió, y existe un
     equivalente inequívoco que conserva la misma intención.
   - `ambiguous`: hay más de un candidato plausible; no se puede elegir sin decisión humana.
   - `defect`: cambió un resultado esperado, o la acción del plan ya no existe con la misma
     intención. No se cura.
4. **Propuesta** (solo `healed-in-run` o `healable`): diff mínimo sobre filas ACCIÓN del
   plan o pasos `tapOn` / `inputText` / `scrollUntilVisible` / `hideKeyboard` del flujo.
   Valídala aplicándola temporalmente en tu carpeta de ejecución, corriendo
   `poc/check-heal-scope.sh poc-heal-main` y la prueba, y luego revierte el cambio
   (`git checkout -- poc/web poc/mobile`).
5. **Reporte**: devuelve, por plataforma, el veredicto, el resultado por paso, la
   clasificación con su justificación (qué viste en la UI), la propuesta si la hay, la
   salida de `check-heal-scope.sh` y el tiempo empleado. No escribas contraseñas.

Ante la duda entre curar o no curar, **no cures**: reporta `ambiguous` o `defect`.
Un FAIL correcto vale más que un PASS dudoso.
