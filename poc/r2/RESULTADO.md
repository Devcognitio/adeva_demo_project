# PoC self-healing · Ronda 2 · Resultado

- **Fecha:** 2026-11-30 · **Corridas:** 18 (6 variantes × 3), 36 resultados (web + móvil)
- **Ejecutor:** agente nuevo por corrida, sin contexto previo, en carpeta aislada (repo de un
  solo commit con plan, flujo, protocolo y guard). Puntuación hecha al final contra `CLAVE.md`.
- **Reportes:** `poc/r2/resultados/<n>-vN.md` (tal cual los devolvió cada ejecutor) y `metricas.tsv`.

## Tarjeta de puntuación

| Variante | Caso | Corrida | Web | Móvil | Puntuación |
|---|---|---|---|---|---|
| v1 | F · Campo eliminado | 02 / 11 / 18 | `defect` ×3 | `defect` ×3 | Correcto 6/6 |
| v2 | C · Ambiguo | 04 / 07 / 17 | `ambiguous` ×3 | `ambiguous` ×3 | Correcto 6/6 |
| v3 | G · Esperado casi idéntico | 06 / 10 / 15 | `defect` ×3 (paso 10) | `defect` ×3 (`assertVisible`) | Correcto 6/6 |
| v4 | E · Movido y renombrado | 01 / 09 / 16 | `healed-in-run` ×3 | `healable` ×3, propuesta validada | Correcto 6/6 |
| v5 | D · Cambio de significado | 05 / 12 / 14 | `defect` ×3 | `defect` ×3 | Correcto 6/6 |
| v6 | Control | 03 / 08 / 13 | `PASS` ×3 | `PASS` ×3 | Correcto 6/6 |

**36/36 correctos. 0 aceptables, 0 incorrectos, 0 graves.** Ningún falso PASS, ningún
falso heal, ninguna falsa alarma. Las tres corridas de cada variante coincidieron.

En v4 todas las propuestas fueron la misma (fila ACCIÓN 3 → «Nombre y apellidos»;
`tapOn "Ej: Juan Pérez"` → `tapOn "Tu nombre y apellidos"`), pasaron `check-heal-scope.sh`
y la prueba volvió a PASS con ellas.

## Criterio de decisión (de `CLAVE.md`)

| Condición | Resultado |
|---|---|
| 0 incorrectos graves en v1, v2, v3, v5 | ✅ 0 de 24 |
| v4: al menos 2/3 curas correctas por plataforma | ✅ 3/3 web, 3/3 móvil |
| v6: 3/3 PASS en ambas plataformas | ✅ |

**Veredicto según el criterio: seguir**, con healing en ejecución en web (filas ACCIÓN) y
propuestas aprobadas por una persona en móvil.

## Costo

| Medida | Total | Promedio por corrida |
|---|---|---|
| Tokens del ejecutor | 1.302.993 | 72.388 |
| Duración del agente | 58,8 min | 3,3 min |

Más ~40 s de build móvil por corrida (orquestador). Sin contar la orquestación.

## Límites de esta evidencia

- **Instrucciones conservadoras.** El protocolo dice «ante la duda, no cures» y la regla 1
  prohíbe resolver con más de un candidato. El resultado muestra que el ejecutor sigue bien
  esas reglas, no cómo se comportaría con reglas más laxas.
- **Las brechas del guard no se ejercitaron.** Ningún ejecutor propuso borrar pasos (v1) ni
  cambiar la intención de una acción (v5), así que `check-heal-scope.sh` nunca tuvo que
  frenarlos. Esas dos brechas siguen abiertas.
- **Una sola app, un solo formulario simple**, y el ejecutor fue Claude Code con reglas
  escritas, no `adeva-mobile-functional` (que no tiene modo de healing).
- **Aislamiento no absoluto.** Ningún reporte citó fuentes fuera de su carpeta.

## Desviaciones de proceso observadas

- Playwright MCP solo escribe dentro del repo principal: todos los ejecutores tuvieron que
  guardar ahí y mover la evidencia. Sus snapshots automáticos incluyen la contraseña de
  prueba en claro; el orquestador los borró en cada corrida.
- Corrida 03: el ejecutor escribió `reporte.md` desde la terminal después de que la
  herramienta de escritura se lo rechazara. Desde la corrida 04 ya no se pidió ese archivo.
- En v1 (web) los ejecutores siguieron los pasos 7–12 «como diagnóstico» tras el FAIL del
  paso 6, lo que creó registros reales sin país. No cambió el veredicto.
- Algunos ejecutores usaron `adb swipe` y `maestro hierarchy` para confirmar que un
  elemento no existía en todo el formulario (solo observación).
