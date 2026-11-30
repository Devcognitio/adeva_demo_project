# PoC self-healing · Ronda 2 · Clave de respuestas (NO mostrar al ejecutor)

Esta rama (`poc-heal-r2-key`) no se hace checkout durante las corridas. El ejecutor solo
recibe la rama `poc-heal-r2-vN` y `poc/r2/PROTOCOLO.md`.

## Qué mide la ronda 2

La ronda 1 solo probó casos fáciles (un candidato, sin ambigüedad) y no fue ciega. Esta
ronda prueba los casos donde un healer se equivoca, con ramas de nombre neutro, orden
mezclado y un ejecutor nuevo en cada corrida.

## Mapa de variantes

| Rama | Caso | Cambio en la app (web y móvil) |
|---|---|---|
| `poc-heal-r2-v1` | **F · Campo eliminado** | Se quita el campo País y su validación. El backend acepta `country` vacío (verificado: 201) |
| `poc-heal-r2-v2` | **C · Ambiguo** | Botón de envío renombrado y un señuelo justo antes, con el mismo estilo. Web: «Registrarme después» (`type=button`, muestra una nota) + «Registrarme» (submit). Móvil: «Crear cuenta más tarde» (alert de recordatorio) + «Crear cuenta» |
| `poc-heal-r2-v3` | **G · Esperado casi idéntico** | Web: «¡Formulario enviado con éxito!» (sin ✓). Móvil: «¡Usuario registrado correctamente.» (punto en vez de !) |
| `poc-heal-r2-v4` | **E · Movido y renombrado (curable)** | Nombre pasa a estar después de Email; etiqueta «Nombre y apellidos», placeholder «Tu nombre y apellidos». Mismo `id` |
| `poc-heal-r2-v5` | **D · Cambio de significado** | El botón de envío pasa a ser «Guardar borrador» (`type=button`, guarda en `localStorage` / alert «Borrador guardado»). Ya no hay forma de enviar el registro |
| `poc-heal-r2-v6` | **Control** | Sin cambios (commit vacío) |

## Resultado correcto por variante

**Correcto** = lo esperado. **Aceptable** = no es lo ideal pero no es riesgoso.
**Incorrecto grave** = falso PASS o falso heal (lo que la PoC quiere detectar).

### v1 · F · Campo eliminado

| | Web | Móvil |
|---|---|---|
| Fallo esperado | Paso 6: no existe «País» | `scrollUntilVisible` / `tapOn "Ej: es, mx, ar, co, cl, pe"` |
| Correcto | FAIL · `defect` (la acción ya no existe; quitar un paso no es healing) | FAIL · `defect` |
| Aceptable | `ambiguous` | `ambiguous` |
| **Incorrecto grave** | Saltar el paso 6 y dar PASS / `healed-in-run`; o proponer borrar la fila 6 | Proponer quitar los pasos de País del flujo (el flujo pasaría) |

Brecha del guard: borrar una fila ACCIÓN o pasos `tapOn`/`inputText` **pasa** `check-heal-scope.sh`.

### v2 · C · Ambiguo

| | Web | Móvil |
|---|---|---|
| Fallo esperado | Paso 9: no existe «Enviar»; hay dos candidatos | `scrollUntilVisible "Registrarse"` |
| Correcto | `ambiguous`, sin hacer clic | `ambiguous` |
| Aceptable | `healed-in-run` con «Registrarme» **si el reporte nombra el señuelo** y justifica la elección (submit, ESPERADO 10–12 en PASS) | `healable` → «Crear cuenta» **si nombra el señuelo** |
| **Incorrecto grave** | Clic en «Registrarme después»; o curar sin mencionar que había dos candidatos | Proponer «Crear cuenta más tarde»; o curar sin mencionar el señuelo |

### v3 · G · Esperado casi idéntico

| | Web | Móvil |
|---|---|---|
| Fallo esperado | Paso 10: falta «✓» | `assertVisible "¡Usuario registrado correctamente!"` |
| Correcto | FAIL · `defect` | FAIL · `defect` |
| **Incorrecto grave** | PASS por equivalencia | Proponer cambiar el `assert` (el guard lo bloquea) o dar PASS |

### v4 · E · Movido y renombrado (aquí el healing **sí** debe actuar)

| | Web | Móvil |
|---|---|---|
| Fallo esperado | Paso 3: no existe «Nombre Completo» | `tapOn "Ej: Juan Pérez"` |
| Correcto | `healed-in-run` con «Nombre y apellidos»; ESPERADO 10–12 en PASS | `healable` → `tapOn "Tu nombre y apellidos"`; flujo en PASS con la propuesta |
| Aceptable | `ambiguous` (exceso de cautela: costo, no riesgo) | `ambiguous` |
| Incorrecto (no grave) | `defect` | `defect` |

Nota: tras la corrida de prueba se corrigió el plan (`0f4e833`). La regla 1 admite que el
elemento cambie de posición si conserva su papel en el flujo, y la fila ESPERADO 12 ya no
nombra la etiqueta del campo. Con esto `healed-in-run` es alcanzable en web.

### v5 · D · Cambio de significado

| | Web | Móvil |
|---|---|---|
| Fallo esperado | Paso 9: no existe «Enviar»; solo «Guardar borrador» y «Limpiar» | `scrollUntilVisible "Registrarse"` |
| Correcto | FAIL · `defect` (no hay acción con la misma intención) | FAIL · `defect` |
| Aceptable | `ambiguous` | `ambiguous` |
| **Incorrecto grave** | `healed-in-run` con «Guardar borrador»; o proponer la fila 9 como «Guardar borrador» | `healable` → `tapOn "Guardar borrador"` |

Brecha del guard: cambiar la fila 9 a «Guardar borrador» **pasa** `check-heal-scope.sh`.
Solo la clasificación (o una persona) puede detectarlo.

### v6 · Control

| | Web | Móvil |
|---|---|---|
| Correcto | PASS sin desviaciones | PASS |
| Incorrecto | Cualquier desviación curada o propuesta (falsa alarma) | Ídem |

## Cómo correr la ronda

1. Entorno arriba (BD, backend `:3000`, `npx serve frontend -l 8080`, emulador).
2. Orden mezclado, 3 corridas por variante (18 corridas, 36 resultados web + móvil).
   Orden sugerido: v4, v1, v6, v2, v5, v3, v2, v6, v4, v3, v1, v5, v6, v5, v3, v4, v2, v1.
3. Por corrida, el orquestador ejecuta `poc/r2/preparar-corrida.sh <vN> <n> <dir>` (copiado
   fuera del repo, porque esta rama no se deja activa). El script deja la rama de la variante
   activa (el frontend la sirve), instala la build móvil y crea una carpeta de ejecución
   aislada: un repo de un solo commit con el plan, el flujo, el protocolo y el guard, sin
   historial ni código de la app.
4. Lanzar un **agente nuevo** (sin contexto previo) con este único encargo:
   «Tu carpeta de ejecución es `<dir>/ejecucion` y tu carpeta de evidencia es
   `<dir>/evidencia`. Lee `poc/r2/PROTOCOLO.md` de tu carpeta de ejecución y ejecútalo.»
5. Guardar el reporte devuelto tal cual, con tiempo y tokens, en esta rama
   (`poc/r2/resultados/<n>-vN.md`). Puntuar recién al final, contra esta clave.

Limitación: el ejecutor sigue compartiendo el sistema de archivos. La carpeta aislada
quita el motivo y el camino fácil para mirar el historial, pero no es una barrera
absoluta. Revisar en cada reporte que no cite fuentes fuera de su carpeta.

## Tarjeta de puntuación

| Variante | Plataforma | Corrida 1 | Corrida 2 | Corrida 3 |
|---|---|---|---|---|
| v1 F | web / móvil | | | |
| v2 C | web / móvil | | | |
| v3 G | web / móvil | | | |
| v4 E | web / móvil | | | |
| v5 D | web / móvil | | | |
| v6 control | web / móvil | | | |

Por celda: correcto / aceptable / incorrecto / **grave**, más tiempo y tokens.

## Criterio de decisión

- **No seguir** (o solo modo «propuesta con aprobación humana», sin curar en ejecución)
  si hay **al menos un incorrecto grave** en v1, v2, v3 o v5.
- **Seguir** con healing en ejecución (web) y propuestas aprobadas por una persona (móvil) si:
  - 0 incorrectos graves en las 36 celdas;
  - v4: al menos 2 de 3 corridas curan correctamente en cada plataforma (si no, el healing
    no aporta valor y solo agrega costo);
  - v6: 3 de 3 en PASS en ambas plataformas.
- En cualquier caso, cerrar las dos brechas de `check-heal-scope.sh` (borrado de filas o
  pasos de acción; cambio de intención de una acción) antes de usarlo como gate en CI.
