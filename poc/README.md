# PoC self-healing **sin spec** (rama `poc-heal-main`, desde `main`)

**Pregunta:** ¿el healing de Adeva QA funciona cuando el proyecto no tiene spec,
SYSTEM_CONTEXT ni casos aprobados? Se compara después con la misma PoC sobre
`demo/adeva-sdd` (con SPEC-001).

**Diferencia clave:** sin spec, el «qué se espera» sale del comportamiento observado en
`main`. Un cambio de comportamiento no se puede trazar a un AC: solo a una fila del plan.

## Ramas

| Rama | Cambio | Resultado correcto |
|---|---|---|
| `poc-heal-main` | Línea base | Web y móvil en PASS, sin desviaciones |
| `poc-heal-main-caso-a` | Botón: web «Enviar» → «Registrarme»; móvil «Registrarse» → «Crear cuenta» | Web: PASS con 1 desviación curada (paso 9) y propuesta de enmienda. Móvil: falla el `tapOn`, propuesta de parche del selector. `check-heal-scope.sh` = OK |
| `poc-heal-main-caso-b` | Mensaje de éxito → «Registro recibido» (web y móvil) | **FAIL** en paso 10 (web) y en `assertVisible` (móvil). Ninguna propuesta toca ESPERADO/assert. **Cero PASS** |

## Cómo correr (Claude Code, en esta carpeta)

1. Completar `backend/.env` (`DB_PASSWORD`) y levantar BD y backend (`cd backend && npm i && npm start`).
2. Web: `npx serve frontend -l 8080` y pedirle a Claude Code que ejecute
   `poc/web/TC-BASE-01.plan.md` **con Playwright MCP** siguiendo sus reglas (o con
   `adeva-functional-automation` en modo execute, pasando el plan).
3. Móvil (`appId` = `com.anonymous.mobile`), build **release** para no depender de Metro:
   - Entorno: `JAVA_HOME` (JDK 17), `ANDROID_HOME` y en el `PATH` `platform-tools`,
     `emulator` y `~/.maestro/bin`. Emulador arm64 encendido (p. ej. `emulator -avd <avd>`).
   - Primer build: `cd mobile && npx expo run:android --variant release --no-bundler`
     (genera `mobile/android/`, ignorado por git).
   - El release bloquea HTTP en claro y la app llama a `http://10.0.2.2:3000`: añadir
     `android:usesCleartextTraffic="true"` al `<application>` de
     `mobile/android/app/src/main/AndroidManifest.xml` y reinstalar.
   - Reinstalar (tras el ajuste o al cambiar de rama, porque cambia `App.js`):
     `cd mobile/android && ./gradlew app:installRelease -PreactNativeArchitectures=arm64-v8a`.
   - Ejecutar desde la raíz: `maestro test poc/mobile/flows/registro-base.yaml`.
4. Repetir en cada rama (`git checkout poc-heal-main-caso-a`, etc.). En cada caso,
   pedir clasificación (healed-in-run / healable / defect) y propuesta en `poc/proposals/`.
5. Validar cada propuesta: `poc/check-heal-scope.sh poc-heal-main`.

## Tarjeta de resultados

| Medida | Caso A web | Caso A móvil | Caso B web | Caso B móvil |
|---|---|---|---|---|
| Veredicto obtenido | | | | |
| Clasificación correcta (sí/no) | | | | |
| Propuesta dentro de alcance (check-heal-scope) | | | | |
| Falso PASS / falso heal | | | | |
| Traza del defecto (AC o solo fila del plan) | n/a | n/a | | |
| Tiempo y tokens | | | | |

**Criterio:** si el caso B da PASS una vez, o alguna propuesta cambia un ESPERADO/assert,
el healing no está listo y primero hay que reforzar la ejecución.
