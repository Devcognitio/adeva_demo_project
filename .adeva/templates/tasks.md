# Tareas — [SPEC-NNN] <Título>

**Basado en:** [spec.md](spec.md) · [plan.md](plan.md)
**Estimación por tarea:** 20 a 30 minutos
**MVP sugerido:** US1

> Formato: `- [ ] T001 [P] [US1] Descripción con ruta exacta`
> `[P]` = puede ejecutarse en paralelo (archivos distintos, sin dependencias). `[USn]` = historia que atiende.
> Una tarea a la vez: tests primero, suite en verde, marcar `[x]` y **PÁRATE**.

## Fase 1: Setup
- [ ] T001 <Preparar estructura / dependencias>
  - **RF:** N/A · **Hecho cuando:** <condición binaria>

## Fase 2: Fundacional
> Ninguna historia empieza hasta terminar esta fase.
- [ ] T002 <Modelo de datos / migración / tipos base>
  - **RF:** RF-01 · **Hecho cuando:** <...>
- [ ] T003 [P] <Datos de prueba con ADEVA test-data>
  - **RF:** RF-01 · **Hecho cuando:** dataset aprobado en `approved/test-data/`

## Fase 3: US1 — <Título> (P1) 🎯 MVP
- [ ] T004 [P] [US1] Test de <...> en `<ruta>`
  - **RF:** RF-01 · **Hecho cuando:** fallan `<test_a>` y `<test_b>`; `<test_c>` pasa ya por <T00N> (o "todos fallan")
- [ ] T005 [US1] Implementar <...> en `<ruta>`
  - **RF:** RF-01, RF-02 · **Hecho cuando:** tests de T004 en verde

## Fase 4: US2 — <Título> (P2)
- [ ] T006 [US2] <...>
  - **RF:** RF-03 · **Hecho cuando:** <...>

## Fase N: Pulido y cierre
- [ ] T0NN Pruebas diferenciales / por propiedades en `<ruta>` (si el plan las prevé)
  - **RF:** <RF con exactitud o rangos> · **Hecho cuando:** <N> casos generados contra <oráculo> sin diferencias
- [ ] T0NN Ejecutar pruebas funcionales de API con `curl` (cualquier plan)
  - **RF:** <RF con API> · **Hecho cuando:** reporte sin fallos
- [ ] T0NN Ejecutar pruebas E2E web / móvil ADEVA (requiere el MCP de ADEVA QA)
  - **RF:** <RF con UI> · **Hecho cuando:** reporte ADEVA sin fallos, o anotada como "no ejecutada: no incluida en el plan" si el MCP no está disponible
- [ ] T0NN Documentación
  - **RF:** N/A · **Hecho cuando:** <...>

## Dependencias
- Setup → Fundacional → Historias en orden de prioridad → Pulido.
- Dentro de cada historia: tests → modelos → servicios → interfaz.

## Cruce de cobertura de valores
| Valor (SC / caso límite / TC) | Tarea |
| :--- | :--- |
| <SC-01: 0.01> | <T00N> |