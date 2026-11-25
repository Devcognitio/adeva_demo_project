# Control de cambios — [SPEC-NNN] <Título>

> Ante un cambio de alcance no se toca código: primero se actualiza la spec, se muestra el diff y se espera la aprobación. Después se actualizan en cascada `plan.md` y `tasks.md`.

## CAMBIO-001 — <Título del cambio>
- **Fecha:** <AAAA-MM-DD>
- **Solicitado por:** <Nombre>
- **Motivo:** <Por qué surge>
- **Estado:** <Propuesto · Aprobado · Rechazado>

**Diff en `spec.md`:**
```diff
+ - **RF-XX (Event-driven):** Cuando ..., el sistema debe ...
```

**Impacto:**
- `plan.md`: <secciones afectadas>
- `tasks.md`: <tareas nuevas, modificadas o invalidadas>
- Artefactos ADEVA: <historia de usuario y casos de prueba a regenerar>
- Análisis de impacto en el código: <reporte de `dev.impact-analysis` (`reports/adeva-impact-analysis/...`) o rastreo manual de dependencias; N/A si aún no hay código>
- Regresiones esperadas: <módulos y pruebas en riesgo>
