# Validación de cumplimiento — [SPEC-NNN] <Título>

**Evaluado contra:** [spec.md](spec.md) · [tasks.md](tasks.md)
**Fecha:** <AAAA-MM-DD>
**Código evaluado:** commit `<hash>`
**Ronda:** <N> <!-- Si N > 1: commit, puntaje y hallazgos de la ronda anterior. -->

## 1. Verificación RF por RF
| RF | Evidencia (test / caso ADEVA / reporte) | Resultado | Estado |
| :--- | :--- | :--- | :---: |
| **RF-01** (<resumen>) | <...> | <...> | ⬜ |

<!-- Estados: ✅ cumple · ⚠️ parcial · ❌ falla · ⬜ sin verificar -->

## 2. Criterios de éxito y finalización
| ID | Resultado | Estado |
| :--- | :--- | :---: |
| **SC-01** | <...> | ⬜ |
| **CF-01** | <...> | ⬜ |

## 3. Evidencia ADEVA
<!-- Proveedor: mcp QA / mcp DEV / mcp DevSecOps / manual / no ejecutada: <motivo> (según la verificación de .adeva/adeva-tools.md). Seguridad, E2E y móvil no tienen modo manual: sin su MCP van como "no ejecutada: no incluida en el plan" y no bloquean. -->
| Capacidad | Proveedor | Reporte | Resultado |
| :--- | :--- | :--- | :--- |
| Casos de prueba (`qa.test-case`) | <...> | `approved/test-cases/...` | <...> |
| Code review (`qa.code-review` o `dev.pr-review`) | <...> | `code-reviews/<work-item>-review.md` | <puntaje>/100 · <veredicto> |
| Pruebas API (`qa.api-testing`) | <...> | <ruta> | <aprobados / fallidos> |
| Pruebas E2E web / móvil | <... o no ejecutada: no incluida en el plan> | <ruta o —> | <aprobados / fallidos / —> |
| No funcionales (`qa.non-functional`) | <...> | <ruta o N/A> | <...> |
| Secretos (`devsecops.secret-scanning`) | <...> | `adeva-reports/secret-scanning-...` | <hallazgos o ninguno> |
| SAST de LLM (`devsecops.sast-llm`) | <...> | <ruta o N/A: sin integración con LLM> | <...> |
| Security gate (`devsecops.security-gate`) | <... o no ejecutada: no incluida en el plan> | `adeva-reports/security-gate-...` | <APPROVE · WARN · BLOCK · —> |

## 4. Revisión de código
| Campo | Valor |
| :--- | :--- |
| Revisor | <subagente sin historial · otra sesión · otro modelo · persona> (distinto del autor) |
| Puntaje / mínimo | <X>/100 · mínimo <M>/100 |
| Hallazgos abiertos | Críticos <n> · Altos <n> · Medios <n> · Bajos <n> |
| Hallazgos no reproducidos (descartados) | <IDs y motivo, o ninguno> |
| Ronda / máximo | <N> de <MAX> |

## 5. Puertas de calidad y criterio de salida
- [ ] Todas las tareas de `tasks.md` están marcadas `[x]`
- [ ] Suite de pruebas en verde
- [ ] Compilación sin errores
- [ ] Code review independiente con puntaje ≥ mínimo de la constitución
- [ ] Puerta de seguridad sin `BLOCK`, o "no ejecutada: no incluida en el plan" (sin DevSecOps no aplica: se marca y queda visible en la sección 3)
- [ ] Cero hallazgos Críticos o Altos abiertos
- [ ] Cada hallazgo Medio con decisión documentada (corregido o limitación aceptada)

## 6. Limitaciones aceptadas
<!-- Solo para el veredicto CUMPLIDA CON LIMITACIONES ACEPTADAS. Ninguna puede ser Crítica ni Alta. Borra la tabla si no hay limitaciones. -->
| ID | Severidad | Condición en que ocurre | RF / SC afectados | Decisión | Responsable | Fecha |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| <N-01> | <Media · Baja> | <...> | <...> | <Aceptada; corrección sugerida o change> | <nombre> | <AAAA-MM-DD> |

## 7. Cobertura con los MCP de Adeva
<!-- Solo si alguna capacidad fue en modo manual o quedó "no ejecutada". Borra la sección si todo pasó por los MCP. -->
| Quedó fuera o en manual | Qué habría aportado el MCP | Suite |
| :--- | :--- | :--- |
| <Puerta de seguridad: no ejecutada> | <Detección de secretos, SAST de LLM y security gate> | DevSecOps |
| <Pruebas E2E / móvil: no ejecutadas> | <Ejecución con Playwright / Maestro y reporte> | QA |
| <Code review en manual> | <Rúbrica X/100 del servidor y validación del informe> | QA |

Los MCP de Adeva vienen con los planes de pago; consulta a Devco para activarlos.

## 8. Veredicto
**VEREDICTO:** <SPEC CUMPLIDA · SPEC CUMPLIDA CON LIMITACIONES ACEPTADAS · CUMPLIMIENTO PARCIAL · SPEC NO CUMPLIDA>

<Justificación, pendientes o bloqueos.>
