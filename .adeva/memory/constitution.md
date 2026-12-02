<!--
Sync Impact Report
- Versión: 1.0.0 → 1.0.1 (PATCH: corrección de una referencia y de tokens canónicos; ningún principio cambia)
- Motivo: `contexts/SYSTEM_CONTEXT.md` pasó al esquema 2.1, que no numera las secciones; la puerta de cobertura citaba "§5", que ya no existe. Con ADEVA SDD 0.6.2 (sin alias) los marcadores de la constitución deben ir en inglés canónico.
- Principios modificados: ninguno
- Secciones modificadas: Puertas de calidad (la cobertura de reglas de negocio apunta a `## Business Rules` / `BR-xx`; severidades `Critical`/`Medium` y `not-run: not-in-plan` canónicos), Criterio de salida (severidades `Critical`/`High`/`Medium` canónicas), pie (`Version`/`Ratified`/`Last amended`)
- Secciones agregadas o eliminadas: ninguna
- Plantillas que requieren revisión: ninguna (`.adeva/templates/` no cita secciones numeradas del contexto)
- Specs abiertas que requieren revisión: specs/001-validar-registro-usuarios/plan.md (§7 Cobertura cita "reglas de §5 del contexto"; debe decir `## Business Rules`, BR-09)
- Contexto del sistema: contexts/SYSTEM_CONTEXT.md (esquema 2.1); se cierra su conflicto de contexto sobre Business Rules
-->

# Constitución — Adeva Test App (adeva-demo-project)

Principios innegociables del proyecto. Toda spec, plan, tarea y revisión debe cumplirlos. Si un artefacto entra en conflicto con esta constitución, gana la constitución.

## Principios base ADEVA SDD (no se eliminan)

### I. La spec manda
Nada se programa sin `spec.md`, `plan.md` y `tasks.md` aprobados. Si falta una decisión de negocio, el agente se detiene y pregunta; no supone.

### II. Separación QUÉ / CÓMO
La spec describe solo el QUÉ y el POR QUÉ, con requisitos funcionales en sintaxis EARS. El plan describe el CÓMO, sin código fuente. El código vive solo en la fase de implementación.

### III. Test-First (NO NEGOCIABLE)
Para cada tarea: se escriben los tests, se ven fallar, se implementa y la suite queda en verde. No se entrega código sin su prueba.

### IV. Una tarea a la vez
Se implementa una tarea, se marca `[x]` en `tasks.md` y el agente **se detiene** hasta recibir la orden de continuar.

### V. Trazabilidad total
Cada RF se traza a componentes (plan), tareas (tasks), casos de prueba (ADEVA QA) y evidencia (validation). Un RF sin trazabilidad es un hallazgo CRITICAL.

### VI. Cambio controlado
Ante un cambio de alcance no se toca código: primero se modifica la spec, se muestra el diff, se aprueba y luego se actualizan en cascada plan y tareas.

## Principios del proyecto

### VII. Stack fijo
Backend Node.js ≥ 22 + Express 5 + `mssql` (CommonJS); base de datos SQL Server 2022; web en HTML/CSS/JS vanilla; móvil Expo SDK 57 + React Native 0.86. Ninguna dependencia de producción nueva sin enmendar esta constitución.

### VIII. Arquitectura por capas
Web y móvil acceden a los datos solo a través de la API REST; solo `backend/src` habla con SQL Server, siempre con consultas parametrizadas (prohibido concatenar SQL), y el esquema cambia solo en `database/init.sql`.

### IX. Seguridad y datos sensibles
Ningún secreto nuevo en el repositorio (van en `.env`, no versionado), nunca se guarda el número completo de tarjeta ni el CVV, y no se usan datos personales ni tarjetas reales.

### X. Simplicidad
Se elige la solución más simple que cumpla la spec. Nada de abstracciones especulativas ni "future-proofing". Toda complejidad extra se justifica en *Complexity Tracking* del plan.

## Puertas de calidad
- Build: `npm ci` sin errores en cada componente tocado (`backend`, `frontend`, `mobile`) y la API arranca con `npm start`.
- Tests: `npm test` del backend en verde con el test runner nativo de Node (`node:test`, sin dependencias nuevas); el script actual que no ejecuta pruebas se reemplaza en la primera spec que toque el backend.
- Cobertura mínima de 80 % de líneas y 70 % de ramas sobre los archivos de `backend/src` que toca la spec, y 100 % de las reglas de negocio afectadas de la sección `## Business Rules` de `contexts/SYSTEM_CONTEXT.md` (identificadas como `BR-xx`), medida con `node --test --experimental-test-coverage --test-coverage-lines=80 --test-coverage-branches=70` y aplicada como puerta automática (la ejecución falla por debajo del umbral).
  - La cobertura mide código ejecutado, no rangos del dominio: la cobertura de ramas no garantiza que se haya probado cada operando de una condición compuesta (cobertura de condición/decisión) ni los extremos de los datos. Eso lo cubren los valores límite y, cuando la spec lo pide, las pruebas diferenciales o por propiedades.
- Code review ADEVA con puntaje ≥ 80/100, hecho por un revisor distinto del autor (subagente sin historial, otra sesión, otro modelo o persona).
- Puerta de seguridad: sin `BLOCK` del security gate de ADEVA DevSecOps (`BLOCK` cuenta como hallazgo `Critical` y `WARN` como `Medium`). Sin la suite DevSecOps la puerta no aplica: se registra como `not-run: not-in-plan` y no bloquea.

### Criterio de salida de la validación
Una ronda de code review aprueba solo si:
1. El puntaje es ≥ 80/100.
2. No queda ningún hallazgo `Critical` ni `High` abierto.
3. Cada hallazgo `Medium` tiene una decisión documentada: se corrige o el responsable lo acepta como limitación.

Se permiten hasta 3 rondas. Al llegar al máximo, el responsable decide entre cerrar con limitaciones aceptadas, abrir un cambio o suspender la spec. Solo el responsable acepta limitaciones, y nunca una `Critical` o `High`.

## Idioma
Español para specs, documentación, artefactos ADEVA y textos de interfaz; identificadores de código, nombres de tablas y mensajes de commit (Conventional Commits) en inglés.

## Gobernanza
- Esta constitución prevalece sobre cualquier otra práctica del proyecto.
- Toda enmienda requiere: motivo documentado, aprobación del responsable técnico y revisión de impacto sobre plantillas y specs abiertas (se registra en el *Sync Impact Report* al inicio del archivo).
- Versionado semántico:
  - **MAJOR:** se elimina o redefine un principio de forma incompatible.
  - **MINOR:** se agrega un principio o sección, o se amplía materialmente una guía.
  - **PATCH:** aclaraciones, redacción o correcciones menores.
- Los principios I a VI son la base ADEVA SDD y no pueden eliminarse; solo endurecerse.
- `/adeva-plan` y `/adeva-analyze` verifican el cumplimiento; una violación sin justificar bloquea el avance.

**Version:** 1.0.1 | **Ratified:** 2026-11-25 | **Last amended:** 2026-12-02
