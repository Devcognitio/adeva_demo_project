# Contrato de herramientas ADEVA

Los comandos de ADEVA SDD nunca llaman a una herramienta concreta: piden una **capacidad** (`qa.user-story`, `dev.impact-analysis`, `devsecops.security-gate`…). Dos archivos la resuelven:

- [`adeva-capabilities.json`](adeva-capabilities.json): **catálogo** de capacidades, suites y proveedores. Lo mantiene el kit y se reemplaza al actualizarlo; no lo edites en el proyecto.
- [`adeva-tools.json`](adeva-tools.json): **configuración** del proyecto (`provider`, `resolution_order`, `language` y qué `suites` usar). Se conserva al reinstalar. Si es de la versión 1.x y trae su propio catálogo (`capabilities`, `providers`), ignora ese catálogo: el vigente es `adeva-capabilities.json`.

Hay tres suites, cada una con su servidor MCP: **ADEVA QA** (`qa.*`), **ADEVA DEV** (`dev.*`) y **ADEVA DevSecOps** (`devsecops.*`). ADEVA SDD es gratuito y funciona completo sin ellas; los MCP de Adeva vienen con los planes de pago. Sin la suite, cada capacidad sigue su `manual_mode` en el catálogo:

- **`equivalent`:** el agente produce el artefacto equivalente (modo manual), con las mismas reglas y rutas.
- **`none`** (seguridad de DevSecOps, E2E web y móvil): no se simula. Se registra como **"no ejecutada: <motivo>"** donde la fase lo pida (tarea, plan o `validation.md`) y **nunca bloquea** una fase ni el veredicto. El motivo es el estado real de la suite: "no incluida en el plan" si no está instalada o el plan no la trae; "MCP con error" o "sin permiso" si debería estar y falló (avísalo para reintentar más tarde).

## Servidores MCP de Adeva

Son servidores remotos (HTTPS) con inicio de sesión OAuth 2.0 + PKCE y la cuenta Devco.

| Suite | Servidor | Conector en claude.ai | Nombre sugerido (`claude mcp add`) | Herramientas que usa ADEVA SDD |
| :--- | :--- | :--- | :--- | :--- |
| QA | `adeva-mcp-qa` | Adeva QA | `adeva-qa` | `adeva-system-context`, `adeva-user-story`, `adeva-test-case`, `adeva-test-data`, `adeva-code-review`, `adeva-non-functional`, `adeva-api-testing`, `adeva-functional-automation`, `adeva-mobile-functional` |
| DEV | `adeva-mcp-dev` | Adeva Dev | `adeva-dev` | `adeva-impact-analysis`, `adeva-test-generator`, `adeva-pr-review` |
| DevSecOps | `adeva-mcp-devsecops` | Adeva DevSecOps | `adeva-devsecops` | `secret_scanning`, `sast_llm`, `security_gate` |

Cómo conectarlos (el endpoint lo entrega Devco):
- **ADEVA CLI:** se conectan solos según el plan de la cuenta (`free` ninguno; `basic`, `pro` y `enterprise` uno, dos o tres). `/whoami` muestra el plan y `/sdd status` el estado de cada MCP.
- **Claude Code:** `claude mcp add --transport http <nombre sugerido> <endpoint>`; el primer uso abre el inicio de sesión.
- **claude.ai y Cowork:** agrega el conector desde la configuración de conectores.
- **Otros agentes:** agrega un servidor MCP remoto por HTTP con el endpoint en la configuración de MCP del agente.

Después, `adeva-tools` confirma qué suites quedaron disponibles.

### Qué agrega cada suite

| Suite | Sin el MCP (gratis) | Con el MCP (planes de pago) |
| :--- | :--- | :--- |
| **QA** | El agente redacta historia, casos, contexto, datos de prueba y code review con las reglas del kit; los artefactos quedan locales. Las pruebas E2E web y móviles no se ejecutan. | Plantillas y QA Framework de Devco; cada artefacto validado por el servidor (marcadores, aprobación humana); flujo de publicación a Jira, Confluence, Azure DevOps, GitHub, GitLab o Slack; code review con la rúbrica X/100 del servidor; pruebas E2E web (Playwright) y móviles (Maestro); datos de prueba con acceso controlado a la base de datos; propuesta de pruebas de rendimiento y carga (K6). |
| **DEV** | El agente analiza el impacto de un cambio y propone pruebas por su cuenta. | Metodologías de Devco para análisis de impacto, generación de pruebas (normales, límite y error) y revisión de PR, con reportes trazables en `reports/`. |
| **DevSecOps** | La puerta de seguridad no se ejecuta: queda visible como "no incluida en el plan". | Detección de secretos, SAST de integraciones con LLM (OWASP LLM Top 10) y security gate APPROVE / WARN / BLOCK antes de cerrar cada spec. |

### Cómo comunicarlo al usuario

El objetivo es que el usuario sepa qué está dejando de obtener, sin interrumpir su trabajo:

- **En `adeva-tools`:** muestra la tabla anterior para las suites no disponibles.
- **La primera vez en la sesión** que una capacidad va a modo manual o queda "no ejecutada", di en una línea qué habría hecho el MCP y que viene con los planes de pago. No lo repitas en la misma sesión.
- **Al cerrar una validación** con algo "no ejecutado" o en manual, deja la sección *Cobertura con los MCP de Adeva* de `validation.md` con lo que quedó fuera.
- Sé factual: no exageres, no insistas y nunca condiciones ni bloquees el trabajo por no tener un plan.

## Verificación de herramientas ADEVA

Antes de la primera capacidad de una sesión (y siempre en `adeva-tools`), determina el estado de cada suite habilitada en `adeva-tools.json`. No inventes estados.

1. **Si eres ADEVA CLI**, el estado ya viene en tus instrucciones de sistema (*Adeva MCP status*): úsalo tal cual, no lo deduzcas. Depende del plan de la cuenta; en el plan `free` no hay ningún MCP de Adeva y todas las capacidades van a manual.
2. **En cualquier otro agente**, revisa tus herramientas disponibles:
   - **Instalada:** tienes herramientas de un servidor cuyo nombre contiene alguno de los `server_hints` de la suite (por ejemplo `mcp__claude_ai_Adeva_QA__adeva-user-story`), y entre ellas está su `marker_tool`.
   - **Disponible:** está instalada y su conexión no muestra error. Que una herramienta aparezca listada significa que el agente ya se conectó y se autenticó con ese servidor.
   - **Sin permiso:** la primera invocación responde 401, 403 o que el plan no incluye ese MCP. Solo se sabe al invocar.
   - Si no puedes listar tus herramientas, dilo y marca la suite como **no verificada**: se confirma en la primera invocación.
3. Estados posibles: `disponible`, `no instalada`, `sin permiso`, `con error`, `deshabilitada` (en `adeva-tools.json`) y `no verificada`. Con cualquiera distinto de `disponible`, sus capacidades siguen su `manual_mode`; el estado es el motivo que se registra.
4. Con una suite no disponible, sus capacidades siguen su `manual_mode` (modo manual o "no incluida en el plan"). Indícalo una vez por sesión, sin insistir (ver *Cómo comunicarlo al usuario*), junto con qué agrega y cómo obtenerla: los MCP de Adeva vienen con los planes de pago; en ADEVA CLI, con un plan que incluya ese MCP (`/whoami` muestra el plan); en otros agentes, agregando el servidor MCP en su configuración (en Claude, el conector de claude.ai o `claude mcp add`) con la URL que entrega Devco.

## Cómo resolver una capacidad (instrucciones para el agente)

1. Lee `adeva-tools.json`. Si `provider` es distinto de `auto`, usa ese proveedor y no pruebes otros. Si la suite de la capacidad está en `false`, usa manual.
2. Con `provider: auto`, prueba en el orden de `resolution_order` **solo los proveedores con `status: "disponible"`** en `adeva-capabilities.json`; los demás (por ejemplo `pendiente`) se omiten sin intentarlos:
   1. **adeva-cli:** ejecuta el comando `detect`. Si responde, invoca la capacidad con su campo `cli` (o con `providers.adeva-cli.invoke`), pasando las entradas en un archivo JSON temporal (`--input`) y leyendo la salida `--json`. Si **tú eres ADEVA CLI**, no te invoques como proceso: usa el paso **mcp** con tus herramientas.
   2. **mcp:** si la suite está **disponible** (ver la verificación), usa la herramienta de **ese servidor** cuyo nombre es o termina en el campo `mcp` de la capacidad. Cada agente le pone su prefijo (`adeva-qa__adeva-user-story` en ADEVA CLI, `mcp__<servidor>__adeva-user-story` en Claude Code). Nunca uses una herramienta de otra suite con el mismo nombre: `adeva-system-context` existe en QA y en DEV, y `qa.system-context` es la de QA. Llámala con las entradas de la capacidad (`inputs`) más `project_root` (raíz del proyecto) y `preferred_language` (`language`).
   3. **manual:** si la capacidad tiene `manual_mode: "equivalent"`, produce tú el artefacto equivalente, en la ruta de `produces`, siguiendo las mismas reglas de borrador y aprobación. Si tiene `manual_mode: "none"`, no la simules ni inventes su resultado: regístrala como "no ejecutada: <motivo>" (ver arriba) y continúa.
3. **Cuándo pasar al siguiente proveedor y cuándo detenerse:**
   - Pasa al siguiente (e infórmalo) si el proveedor **no ofrece la capacidad**: la suite no está instalada, la herramienta no existe o la rechaza por permisos o por plan (401, 403, "el plan no incluye este MCP").
   - Si la herramienta responde que **falta un requisito suyo** (por ejemplo `blocked_missing_code_review_approval`), corrige la entrada según su mensaje y vuelve a llamarla; no cambies de proveedor.
   - Detente y reporta, sin cambiar de proveedor, si la capacidad existe pero **falla al ejecutarse** (error interno, error a mitad del flujo). Cambiar de proveedor a mitad de un borrador mezcla artefactos de dos orígenes.
4. Antes de invocar, verifica `requires`: si falta un artefacto previo aprobado, detente e indica qué capacidad o comando lo genera.
5. Lee las `notes` de la capacidad: dicen qué exige el servidor.
6. Informa siempre al usuario qué proveedor usaste (adeva-cli, mcp de qué suite o manual).

## Protocolo de persistencia (quién escribe los archivos)

Una herramienta ADEVA no garantiza que el archivo quede en disco. Los servidores MCP preparan el contenido y devuelven un *handoff* con campos como `content_to_persist`, `output_path`, `target_output_path` y `saved_to_disk: false`; **escribirlo es trabajo del agente**. Con cualquier proveedor:

1. Lee la respuesta completa de la herramienta, incluidas las instrucciones del *handoff* (`agent_handoff`, `instruction`).
2. Si trae contenido para persistir (`content_to_persist`, `files` o similar), escríbelo exactamente en la ruta indicada (`output_path` o `target_output_path`), sin resumir ni reformatear. Respeta los marcadores canónicos en inglés (`Status: DRAFT`, `[ ] Approved`…).
3. Si la respuesta indica `saved_to_disk: true`, no lo reescribas.
4. **Verifica releyendo** el archivo: existe, no está vacío y contiene los marcadores esperados. Si falla, repórtalo y no avances de fase.
5. Si la herramienta pide que el agente genere el contenido (por ejemplo `mode: delegated_to_user_agent_llm`, o las herramientas de DEV y DevSecOps, que entregan metodología y plantilla), generarlo es tu tarea: sigue su plantilla y devuélveselo en el campo de borrador o final que indique, o escribe el reporte en su `target_output_path`. Para `qa.code-review`, esa generación la hace un revisor independiente (ver `adeva-validate`).
6. Algunas herramientas piden inspeccionar el proyecto solo con lectura de archivos y sin shell; respétalo mientras dure la invocación.

## Flujo borrador → aprobación → publicación

Todas las capacidades que producen artefactos aprobables (`qa.user-story`, `qa.test-case`, `qa.test-data`…) siguen el mismo ciclo. Los comandos lo referencian en vez de repetirlo. Los reportes de DEV y DevSecOps no se aprueban: se persisten y se citan como evidencia.

| Paso | Qué hace el agente | Entradas MCP típicas | Resultado |
| :--- | :--- | :--- | :--- |
| 1. Borrador | Invoca la capacidad con las entradas de negocio y un **nombre derivado de la spec** (ver abajo). Persiste y verifica. | `draft_*_markdown`, `story_name` / `draft_story_name`, `work_item_id` | `proposals/<tipo>/<slug>.md` con `Status: DRAFT` |
| 2. Revisión | Muestra el borrador al usuario y aplica sus cambios con nuevas llamadas de borrador. Nunca apruebes por tu cuenta. | `draft_*_markdown` | Borrador actualizado |
| 3. Aprobación | Con un "aprobar" explícito, pregunta el destino de publicación y el work item, marca `[x] Approved` y envía el contenido **completo**. | `approved: true`, `final_*_markdown`, `publish_target`, `publish_reference` | `approved/<tipo>/<ID>-<slug>-<timestamp>.md`; el borrador se elimina |
| 4. Registro | Anota la ruta aprobada en la spec (por ejemplo, el campo **Historia ADEVA**) y verifica que el borrador ya no esté en `proposals/`. | — | Trazabilidad spec ↔ artefacto |

Destinos válidos de `publish_target`: `jira`, `confluence`, `azure-devops`, `github`, `gitlab`, `slack`, `solo-local`. Con `solo-local` el ID del archivo es `LOCAL`.

### Nombres de los artefactos
Pasa siempre el nombre corto de la spec (`NNN-nombre`, por ejemplo `001-calculadora-tarifa-envio`) en la entrada `name_input` de la capacidad: `story_name` / `final_story_name` en `qa.user-story`; `work_item_id` en `qa.test-case`, `qa.code-review`, `qa.non-functional` y las pruebas funcionales (o el ID real de Jira o similar si existe); `report_id` en las de DEV. El servidor de QA nombra los casos de prueba con `work_item_id`: sin él, todos los borradores caen en `proposals/test-cases/test-cases.md`. Si la herramienta igual devuelve una ruta genérica sin nombre y ya existe un borrador de otra spec en esa ruta, detente y avisa antes de sobrescribirlo.

## Reglas comunes a todos los proveedores

- **Borrador primero:** todo artefacto aprobable nace en `proposals/` y pasa a `approved/` solo con aprobación explícita del usuario (ver el flujo anterior).
- **Publicación:** al aprobar, pregunta el destino y el work item.
- **Datos:** ninguna inserción o limpieza en base de datos sin aprobación manual.
- **Pruebas funcionales:** API solo con `curl` directo (en cualquier plan, también en manual); E2E web y móvil solo mediante el MCP de ADEVA QA, sin generar scripts locales de automatización. Sin ese MCP, las E2E y móviles quedan "no ejecutadas: <motivo>" y no bloquean.
- **Idioma:** todos los artefactos en el idioma de `language`.

## Convención propuesta para ADEVA CLI

ADEVA CLI ya existe como agente de terminal y trae ADEVA SDD integrado (`adeva sdd init`, comandos `/adeva-*`); ahí las capacidades se resuelven por **mcp** con las herramientas que el CLI conecta según el plan. Lo que sigue pendiente es su **modo de capacidades por línea de comandos**, para que *otros* agentes lo usen como proveedor. Hasta que exista, `providers.adeva-cli.status` es `pendiente` y se omite. El kit asume esta interfaz (a validar con su equipo):

```text
adeva <suite> <capacidad> --project-root <ruta> --lang <es|en|pt> --input <entradas.json> [--approve] [--publish-target <destino>] --json
```

- `<suite>`: `qa`, `dev`, `devsecops`  · `<capacidad>`: el nombre tras el punto (`user-story`, `impact-analysis`…).
- `--input`: las mismas entradas (`inputs`) que recibe la herramienta MCP equivalente.
- Salida `--json` esperada: `{ "status": "draft|approved|error", "files": ["<rutas>"], "handoff": "<instrucciones para el agente>", "score": <opcional> }`.
- Código de salida distinto de 0 = error; el agente lo reporta y no continúa.
- Propuesta para el equipo de ADEVA CLI: que el CLI escriba los archivos él mismo y los liste en `files`, o que devuelva `content_to_persist` + `output_path` como el MCP. En ambos casos el agente aplica el protocolo de persistencia (en el primero, solo verifica).
- Aprobación: `--approve` equivale a `approved: true` del MCP y exige `--publish-target`; el nombre del artefacto va en las entradas con la clave `name_input` de cada capacidad.
- Detección: `adeva --version` solo prueba que el binario existe. Propuesta: `adeva capabilities --json`, que liste las capacidades disponibles para la cuenta y su plan; el agente invoca solo las listadas.

Cuando ese modo exista, basta con ajustar `providers.adeva-cli` (`status: "disponible"` y `detect`) y el campo `cli` de cada capacidad en `adeva-capabilities.json`.
