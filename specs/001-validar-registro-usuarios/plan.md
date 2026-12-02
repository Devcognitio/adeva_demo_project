# Plan de implementación — [SPEC-001] Validación del registro de usuarios

**Basado en:** [spec.md](spec.md) · [qa-review.md](qa-review.md) · [constitución](../../.adeva/memory/constitution.md)
**Fecha:** 2026-11-25

> Describe el CÓMO sin código fuente. Cada decisión lleva su justificación y la alternativa descartada.

## 1. Contexto técnico
| Aspecto | Valor |
| :--- | :--- |
| **Lenguaje / versión** | JavaScript. Backend Node.js ≥ 22 (CommonJS); web en JS vanilla del navegador (script clásico); móvil React Native 0.86 + Expo SDK 57 (Hermes) |
| **Dependencias principales** | Existentes: `express` 5, `mssql`, `cors`, `dotenv`, `morgan`. **Ninguna dependencia nueva** (ni de producción ni de desarrollo) |
| **Almacenamiento** | SQL Server 2022, base `AdevaDemoDB`, tabla `Users` existente. **Sin cambios de esquema** |
| **Pruebas** | `node:test` nativo con cobertura de Node (`--experimental-test-coverage` + umbrales); API con `curl` (`qa.api-testing`); E2E web (`qa.functional-automation`) y móvil (`qa.mobile-functional`) por MCP de ADEVA QA |
| **Plataforma objetivo** | API local en el puerto `PORT` (3000); web servida como estático desde `frontend/`; app Expo (Android/iOS) |
| **Restricciones** | Mismas reglas y mensajes en tres entornos de ejecución (Node, navegador, Hermes); sin `npm` adicional; consultas SQL parametrizadas (VIII); sin secretos nuevos (IX) |
| **Contexto del sistema** | [contexts/SYSTEM_CONTEXT.md](../../contexts/SYSTEM_CONTEXT.md) |

**Hallazgos de la exploración del código:**
- `frontend/app.js` **no lo carga ninguna página**: la lógica real del formulario web es un `<script>` inline en `frontend/index.html` (líneas 335–452). Ese script envía los valores de lista como códigos (`co`, `male`, `sports`), no tiene `novalidate` (la validación nativa del navegador con `required`/`min`/`max` se adelanta a la del JS) y hoy muestra "Error al registrar usuario en el servidor" / "Error de conexión con el backend". `SYSTEM_CONTEXT.md` lo registra en *Important Considerations*.
- La app móvil pide el país como texto libre con el placeholder "Ej: es, mx, ar, co, cl, pe" y guarda género e intereses como códigos.
- `database/init.sql` no fija la intercalación: la base usa la predeterminada del contenedor (`SQL_Latin1_General_CP1_CI_AS`, insensible a mayúsculas), por lo que la restricción `UNIQUE` de `Users.Email` ya compara sin distinguir mayúsculas.
- `backend/src/db.js` abre la conexión al importarse: ningún módulo que se pruebe de forma unitaria puede importar `db.js` ni `routes.js`.

## 2. Constitution Check (GATE)
> Debe pasar antes de diseñar. Se revisa de nuevo al terminar la sección 5.

**Revisión inicial (antes del diseño):**

| Principio | Cumple | Nota |
| :--- | :---: | :--- |
| I. La spec manda | ☑ | Spec Aprobada; QA sin hallazgos abiertos; historia aprobada `LOCAL-001-…-182459.md` |
| II. Separación QUÉ / CÓMO | ☑ | La spec no menciona tecnología; este plan no contiene código |
| III. Test-First | ☑* | Reglas y servicio de registro con test-first en `node:test`. *Web y móvil: excepción acordada en QA (CC-01), justificada en Complexity Tracking |
| IV. Una tarea a la vez | ☑ | Se aplicará en `/adeva-implement` |
| V. Trazabilidad total | ☑ | Matriz completa en la sección 10 (RF-01 a RF-24) |
| VI. Cambio controlado | ☑ | Sin cambios de alcance respecto de la spec aprobada |
| VII–IX. Principios del proyecto | ☑ | VII: sin dependencias nuevas. VIII: web y móvil solo hablan con la API; SQL parametrizado; sin cambios de esquema. IX: sin secretos nuevos; datos de prueba sintéticos |
| X. Simplicidad | ☑ | Un único módulo de reglas copiado a los clientes en vez de un paquete o un bundler (ver Decisión 2) |

**Resultado:** PASA (con dos excepciones justificadas en Complexity Tracking).

## 3. Investigación
- **Incógnita:** ¿Cómo garantizar la unicidad sin distinguir mayúsculas y la concurrencia (RF-15, RF-17)? · **Decisión:** guardar el email normalizado (minúsculas, sin espacios) e insertar directamente; si SQL Server responde violación de unicidad (errores 2627/2601), traducirla a "email duplicado". · **Razón:** la restricción `UNIQUE` existente es atómica y la intercalación predeterminada es insensible a mayúsculas, así que dos inserciones simultáneas no pueden pasar ambas. · **Alternativas evaluadas:** consultar antes de insertar (`SELECT` + `INSERT`) — tiene carrera entre ambos pasos; bloqueo de tabla — innecesario.
- **Incógnita:** ¿Qué intercalación tiene la base? · **Decisión:** se asume `SQL_Latin1_General_CP1_CI_AS` (predeterminada) y la primera tarea de persistencia la verifica. Aunque fuera sensible a mayúsculas, como todos los emails nuevos se guardan en minúsculas y los datos semilla ya lo están, la regla se cumple igual. · **Razón:** `init.sql` no la fija. · **Alternativas evaluadas:** fijar la intercalación en `init.sql` — cambio de esquema innecesario.
- **Incógnita:** ¿Cómo representar "verdadero" en los términos (RF-10)? · **Decisión:** se acepta el booleano `true` (representación técnica de "verdadero") y los textos "sí" y "verdadero" sin distinguir mayúsculas; cualquier otro valor (incluidos `"true"`, `1`, `"on"`, `"si"` sin tilde) es no aceptado. · **Razón:** web y móvil ya envían un booleano; la spec solo admite esos dos valores afirmativos. · **Alternativas evaluadas:** aceptar `"true"` y `1` como hoy — contradice la decisión A-06.
- **Incógnita:** ¿Qué es una "letra" en el nombre (RF-01) en tres entornos de ejecución? · **Decisión:** la clase Unicode "letra" (propiedad `L`), con conteo por puntos de código. · **Razón:** cubre tildes, ñ y nombres de otros idiomas; Node, los navegadores actuales y Hermes de RN 0.86 la soportan. · **Alternativas evaluadas:** rangos latinos explícitos — rechazaría nombres válidos de otros alfabetos sin que la spec lo pida. **Riesgo:** si Hermes no la soportara, TC-031/TC-039 en móvil lo detectan y se usan rangos explícitos solo en esa copia (registrado como cambio).
- **Incógnita:** ¿Qué valor se guarda para país, género e intereses? · **Decisión:** la API recibe nombres visibles (A-05) y guarda los **códigos actuales** (`co`, `female`, `music`…), mapeados por una tabla nombre↔código en el módulo de reglas; los intereses se guardan como hoy (texto separado por comas), sin repetidos y en el orden de la tabla. · **Razón:** los datos existentes usan códigos; mezclar formatos en la misma columna rompería la consistencia. · **Alternativas evaluadas:** guardar el nombre visible — deja la tabla con dos formatos.
- **Incógnita:** ¿Qué se guarda en los opcionales no informados? · **Decisión:** `NULL` en teléfono, edad, intereses y comentarios. · **Razón:** "no informado" es distinto de texto vacío (TC-002). · **Alternativas evaluadas:** texto vacío como hoy — ambiguo.

## 4. Componentes afectados
| Repositorio / módulo | Tipo de cambio |
| :--- | :--- |
| `backend/src/validation/registration-rules.js` | **nuevo** — fuente única de reglas, mensajes, orden, listas nombre↔código, validación y normalización; módulo sin dependencias que funciona en Node, navegador y Hermes |
| `backend/src/users/register-user.js` | **nuevo** — servicio de registro: lee la entrada (camelCase o PascalCase), valida, normaliza, llama al repositorio y arma la respuesta (201/400/409) |
| `backend/src/users/users-repository.js` | **nuevo** — inserción parametrizada en `Users`; traduce la violación de unicidad a "email duplicado" |
| `backend/src/routes.js` | modificado — `POST /users` delega en el servicio; `GET /users` y `POST /transactions` sin cambios |
| `backend/scripts/sync-registration-rules.js` | **nuevo** — copia el módulo de reglas a `frontend/` y `mobile/` |
| `backend/package.json` | modificado — script `test` real (con umbrales de cobertura) y script `sync:rules` |
| `backend/tests/unit/*.test.js` | **nuevo** — pruebas de reglas, servicio y copias |
| `frontend/registration-rules.js` | **nuevo** — copia generada del módulo de reglas |
| `frontend/index.html` | modificado — `novalidate`, valores de lista por nombre visible, mensajes de error para teléfono, edad, intereses y comentarios, texto de éxito, carga de `registration-rules.js` + `app.js` en lugar del script inline |
| `frontend/app.js` | modificado (reescrito) — pasa a ser la lógica activa del formulario web |
| `mobile/registration-rules.js` | **nuevo** — copia generada del módulo de reglas |
| `mobile/App.js` | modificado — validación con el módulo de reglas, valores por nombre visible, placeholder de país con nombres, manejo de 201/400/409/error/sin conexión |

## 5. Diseño
### 5.1. Modelo de datos
Sin cambios de esquema en `Users`. Reglas de escritura:

| Columna | Valor guardado |
| :--- | :--- |
| `FullName` | Sin espacios alrededor y con espacios internos repetidos reducidos a uno (RF-13) |
| `Email` | Minúsculas, sin espacios alrededor (RF-16); unicidad por la restricción `UNIQUE` existente |
| `Password` | Tal como se escribió (RF-13); el cifrado está fuera de alcance |
| `Phone` | Sin espacios alrededor, o `NULL` si no se informó |
| `Age` | Entero, o `NULL` si no se informó |
| `Country` / `Gender` | Código de la tabla nombre↔código (`es`, `mx`, `ar`, `co`, `cl`, `pe`, `other` / `male`, `female`, `other`) |
| `Interests` | Códigos sin repetir, en el orden de la tabla, separados por ", ", o `NULL` |
| `Comments` | Sin espacios alrededor, o `NULL` |
| `Terms` | 1 (solo se guardan registros con términos aceptados) |

Datos no reconocidos en la entrada: se descartan antes de guardar (RF-24).

### 5.2. Contratos / interfaces

**Módulo de reglas** (`registration-rules.js`, mismo contenido en las tres ubicaciones):
- *Constantes:* orden de campos (`fullName`, `email`, `password`, `phone`, `age`, `country`, `gender`, `interests`, `comments`, `terms`), mensaje por campo (tabla §4 de la spec), mensaje de duplicado, de éxito, de error y de conexión, y listas nombre↔código.
- *Validar registro:* recibe un objeto con los 10 campos en camelCase. Devuelve `ok`, la lista ordenada de errores `{ field, message }` y, si es válido, el registro normalizado listo para guardar (con códigos).

**API** — `POST /api/users` (contrato modificado):
- *Entrada:* JSON con los 10 campos en camelCase o PascalCase (regla vigente del sistema). `age` número o texto; `interests` arreglo o texto separado por comas; `country`, `gender` e `interests` por nombre visible; `terms` booleano o texto.
- `201` → `{ message: "¡Usuario registrado correctamente!", user: <registro creado> }`. Se mantiene `user` porque hoy la respuesta devuelve el registro; dejar de exponer la contraseña es de otra spec.
- `400` → `{ errors: [ { field, message } … ] }` en el orden de la tabla (RF-11).
- `409` → `{ errors: [ { field: "email", message: "Este email ya está registrado" } ] }` (RF-15, C-01).
- `500` → sin cambios (fuera de alcance); los clientes muestran el mensaje genérico (RF-21).

**Servicio de registro** (`register-user.js`): recibe el cuerpo de la petición y un repositorio con la operación "insertar usuario"; devuelve `{ status, body }`. No conoce Express ni SQL, así que se prueba con un repositorio falso.

**Repositorio** (`users-repository.js`): "insertar usuario" con el registro normalizado y consulta parametrizada; devuelve el registro creado o señala "email duplicado" ante los errores 2627/2601; cualquier otro error se propaga (→ 500).

### 5.3. Flujo principal
1. **Cliente (web o móvil):** valida con el módulo de reglas. Si hay errores, los muestra (web junto a cada campo, móvil en una alerta con todos en orden) y no envía (RF-18).
2. **Cliente → API:** `POST /api/users` con nombres visibles.
3. **API:** el servicio lee los campos (camelCase o PascalCase, descarta el resto), valida y normaliza. Con errores → `400` sin tocar la base (RF-11, RF-14).
4. **API → SQL Server:** inserción parametrizada. Si hay violación de unicidad → `409` (RF-15, RF-17). Si no → `201` con el mensaje de éxito (RF-12).
5. **Cliente:** `201` → mensaje de éxito y formulario vacío (RF-23) · `409` → mensaje junto al email (web) o en alerta (móvil), conservando los datos (RF-19, RF-20) · `400` → muestra los mensajes recibidos (defensivo; con RF-18 no debería ocurrir) · otro estado → mensaje genérico (RF-21) · fallo de red → mensaje de conexión (RF-22).

## 6. Decisiones técnicas
### Decisión 1: Servicio de registro separado de Express y de la base
- **Justificación:** `db.js` abre la conexión al importarse; separar validación, servicio y repositorio permite test-first con `node:test` sin base de datos (III) y deja la ruta como simple cableado.
- **Alternativa descartada:** validar dentro del handler de `routes.js` — solo se podría probar con la base levantada y no cumpliría la puerta de cobertura.

### Decisión 2: Una fuente de reglas copiada a web y móvil, con prueba de igualdad
- **Justificación:** garantiza los mismos textos y reglas en los tres canales (RF-18, SC-04). La web se sirve como estático desde `frontend/` y la app Expo empaqueta solo `mobile/`, así que ninguna puede importar un archivo de `backend/`. Un script copia el módulo y una prueba unitaria falla si alguna copia difiere de la fuente.
- **Alternativa descartada:** paquete compartido en un workspace npm o configurar `watchFolders` de Metro y un bundler para la web — agrega herramientas y configuración (X. Simplicidad, VII). También se descartó escribir las reglas tres veces a mano: es justo la deriva que SC-04 quiere evitar.

### Decisión 3: Insertar y traducir la violación de unicidad, en vez de consultar antes
- **Justificación:** es atómica, resuelve RF-17 sin código de concurrencia y reutiliza la restricción `UNIQUE` existente.
- **Alternativa descartada:** `SELECT` previo + `INSERT` — tiene una ventana de carrera; habría que agregar una transacción serializable.

### Decisión 4: La API recibe nombres visibles y guarda códigos
- **Justificación:** cumple A-05 sin migrar datos; la tabla nombre↔código vive en el módulo de reglas compartido.
- **Alternativa descartada:** aceptar también los códigos — sería una regla no pedida que contradice "valores fuera de la lista son inválidos".

### Decisión 5: La lógica web pasa a `frontend/app.js` y se elimina el script inline
- **Justificación:** el módulo de reglas debe cargarse como archivo; mover la lógica a `app.js` elimina el código muerto actual y la duplicación que ya confundió a `SYSTEM_CONTEXT.md`.
- **Alternativa descartada:** modificar el script inline y dejar `app.js` muerto — mantiene dos versiones divergentes del formulario.

### Decisión 6: `novalidate` en el formulario web
- **Justificación:** sin él, la validación nativa del navegador (`required`, `min`, `max`) muestra sus propios textos antes que los de la spec (lección LL-02 del QA Framework de ADEVA).
- **Alternativa descartada:** quitar los atributos `required`/`min`/`max` — se pierde la semántica y la accesibilidad del formulario.

### Decisión 7: Mensajes de la app móvil en una alerta con todos los errores en orden
- **Justificación:** la app ya usa alertas; RF-18 pide todos los mensajes en el orden de la tabla. Es el cambio mínimo de interfaz.
- **Alternativa descartada:** mensajes debajo de cada campo — rediseño de la pantalla que la spec no pide.

## 7. Estrategia de pruebas
- **Unitarias (`node:test`, test-first):** reglas por campo con todos los valores de §6 (casos 1–26); servicio de registro con un repositorio falso: 201, 400 con orden, 409, repositorio **no llamado** si hay errores (RF-11, RF-14), lectura camelCase/PascalCase, datos ignorados (RF-24), normalización guardada (RF-13, RF-16), traducción de duplicado.
- **Valores límite:** 3/100/101 (nombre), 254/255 (email), 5/6/64/65 (contraseña), 6/7/20/21 y 6/7 dígitos (teléfono), 17/18/120/121 y `025` (edad), 500/501 con y sin espacios (comentarios), 0 y 4 intereses distintos y repetidos, cadenas vacías, solo espacios, `null` y ausentes en los 10 campos.
- **Diferenciales / por propiedades:** la spec combina 10 reglas con un orden fijo, así que se prueba en forma **exhaustiva combinatoria**: las 2¹⁰ = 1 024 combinaciones de "válido / inválido" por campo, con un valor representativo de cada clase. El oráculo es independiente: la lista esperada es el subconjunto de campos marcados inválidos, en el orden de la tabla. Se comprueba la igualdad exacta de campos, orden y textos, y que `ok` sea verdadero si y solo si no hay inválidos. Propiedades adicionales: la normalización es idempotente, un registro normalizado vuelve a validar como válido, y todo mensaje emitido pertenece a la tabla.
- **Copias:** una prueba unitaria verifica que `frontend/registration-rules.js` y `mobile/registration-rules.js` son idénticos byte a byte a la fuente.
- **Cobertura (puerta):** `node --test` con cobertura y umbrales de 80 % líneas y 70 % ramas sobre `src/validation/registration-rules.js` y `src/users/register-user.js`; 100 % de las reglas afectadas de la sección `## Business Rules` de `contexts/SYSTEM_CONTEXT.md` cubiertas por los casos de arriba: BR-09 (las reglas de esta spec) y las vigentes que reemplaza, BR-01 a BR-06 (unicidad de email, datos obligatorios, validación en los clientes, campos en camelCase o PascalCase, intereses y aceptación de términos). `routes.js` y `users-repository.js` quedan fuera de la puerta unitaria (ver Complexity Tracking) y se cubren con las pruebas de API.
- **Integración / contrato:** `qa.api-testing` con `curl` contra la API y SQL Server levantados: TC-001 a TC-027 y TC-038 a TC-040, incluida la concurrencia (TC-026) y el duplicado contra datos semilla (TC-027).
- **Funcionales ADEVA:** E2E web (`qa.functional-automation`, Playwright MCP): TC-028 a TC-030 y la parte web de TC-034 a TC-037. Móvil (`qa.mobile-functional`, Maestro): TC-031 a TC-033 y la parte móvil de TC-032 y TC-034 a TC-037.
- **No funcionales ADEVA:** `qa.non-functional` en `/adeva-validate`, con una propuesta de carga sobre `POST /api/users` para confirmar que la validación no degrada el p95 (umbral del QA Framework: p95 < 500 ms, errores < 1 %). Los scripts de k6/Artillery que cita `backend/README.md` no existen en el repositorio.
- **Datos de prueba ADEVA:** `qa.test-data` en `/adeva-tasks`: usuario `ana@correo.test` como precondición de duplicados, verificación del semilla `semilla1@example.com`, emails `<caso>@correo.test` únicos por caso, y limpieza de los usuarios de prueba **con aprobación manual**.
- **Cobertura adicional (`dev.test-generator`):** N/A. No se amplía cobertura de código existente: todo el código de lógica es nuevo y se escribe test-first.
- **Puerta de seguridad:** `devsecops.secret-scanning` + `devsecops.security-gate` sobre el proyecto. `sast-llm`: N/A, el código no construye prompts ni usa un LLM.

**Herramientas ADEVA** (según la verificación de `.adeva/adeva-tools.md`; las tres suites están **disponibles**):

| Capacidad | Suite | Proveedor previsto |
| :--- | :--- | :--- |
| `qa.test-data` | QA | mcp |
| `qa.api-testing` | QA | mcp |
| `qa.functional-automation` | QA | mcp |
| `qa.mobile-functional` | QA | mcp |
| `qa.test-case` (aprobación) | QA | mcp |
| `qa.code-review` | QA | mcp |
| `qa.non-functional` | QA | mcp |
| `dev.test-generator` | DEV | N/A (sin código existente que ampliar) |
| `devsecops.secret-scanning` | DevSecOps | mcp |
| `devsecops.sast-llm` | DevSecOps | N/A (sin integración con LLM) |
| `devsecops.security-gate` | DevSecOps | mcp |

## 8. Riesgos y despliegue
- **Orden de despliegue:** backend, web y móvil **en la misma entrega**. La API nueva rechaza los códigos (`co`, `male`) que envían hoy los clientes, así que desplegar solo el backend rompería el registro desde web y móvil. Primero se ejecuta `sync:rules` y la prueba de copias debe estar en verde.
- **Riesgos:**
  - **Puerta de seguridad con BLOCK por un secreto preexistente:** `database/docker-compose.yml` tiene la contraseña de SQL Server escrita en el archivo. `secret_scanning` probablemente lo detecte y `security_gate` puede devolver `BLOCK`, que la constitución trata como hallazgo Crítico y no se puede aceptar como limitación. Esta spec no toca ese archivo. Conviene resolverlo **antes de `/adeva-validate`**, moviéndolo a una variable de entorno en un cambio aparte, o decidirlo al validar.
  - **Soporte de Unicode en Hermes:** ver Investigación; lo detectan TC-031 y TC-039 en móvil.
  - **País por texto libre en móvil:** el usuario debe escribir el nombre ("Colombia"). Se cambia el placeholder para listar los nombres válidos; un picker está fuera de alcance.
  - **`SYSTEM_CONTEXT.md` describe el comportamiento previo a esta spec:** BR-01 a BR-06 son las reglas vigentes que esta spec reemplaza, BR-09 la registra como pendiente de implementar e *Important Considerations* dice que `app.js` no lo carga ninguna página, cosa que cambia la Decisión 5. Al terminar la implementación hay que actualizarlo con `/adeva-constitution`; este plan no puede modificarlo.
  - **Copias del módulo de reglas:** si alguien edita una copia a mano, la prueba de igualdad falla en `npm test`.

## 9. Complexity Tracking
| Violación | Por qué se necesita | Alternativa simple descartada porque |
| :--- | :--- | :--- |
| **III. Test-First** no se aplica con pruebas automáticas locales a la lógica de interfaz de `frontend/app.js` y `mobile/App.js` | No hay framework de pruebas en web ni móvil, y las reglas comunes de ADEVA prohíben generar scripts locales de E2E. La lógica de reglas, que es lo que se puede romper, sí se prueba test-first (vive en el módulo compartido). La interfaz se verifica con TC-028 a TC-037 por el MCP de ADEVA QA (decisión CC-01 de QA) | Agregar Jest/React Native Testing Library al móvil y un runner al navegador suma dependencias y configuración (VII, X) para probar código de presentación que las E2E ya cubren |
| **Puerta de cobertura** excluye `backend/src/routes.js` y `backend/src/users/users-repository.js`, aunque la spec los toca | Ambos requieren la conexión real a SQL Server (`db.js` conecta al importarse). Quedan reducidos a cableado y una consulta parametrizada; se cubren con las pruebas de API contra la base (TC-001 a TC-027, TC-038 a TC-040) | Simular `mssql` o `db.js` con mocks de módulos (experimentales en Node 22) añade complejidad y prueba el mock, no la consulta real |

## 10. Matriz de trazabilidad
| RF | Componente | Prueba prevista |
| :--- | :--- | :--- |
| **RF-01** | `registration-rules.js` (nombre) | Unitarias + combinatoria · TC-003 a TC-006, TC-039 |
| **RF-02** | `registration-rules.js` (email) | Unitarias + combinatoria · TC-007, TC-008 |
| **RF-03** | `registration-rules.js` (contraseña) | Unitarias + combinatoria · TC-010 |
| **RF-04** | `registration-rules.js` (teléfono) | Unitarias + combinatoria · TC-011, TC-012 |
| **RF-05** | `registration-rules.js` (edad) | Unitarias + combinatoria · TC-013, TC-014, TC-040 |
| **RF-06** | `registration-rules.js` (país, nombre↔código) | Unitarias + combinatoria · TC-015, TC-016 |
| **RF-07** | `registration-rules.js` (género, nombre↔código) | Unitarias + combinatoria · TC-016, TC-017 |
| **RF-08** | `registration-rules.js` (intereses) | Unitarias + combinatoria · TC-016, TC-018 |
| **RF-09** | `registration-rules.js` (comentarios) | Unitarias + combinatoria · TC-019 |
| **RF-10** | `registration-rules.js` (términos) | Unitarias + combinatoria · TC-020 |
| **RF-11** | `registration-rules.js` (orden) + `register-user.js` (400, sin insertar) | Combinatoria exhaustiva + unitarias del servicio · TC-021, TC-022 |
| **RF-12** | `register-user.js` (201) + `users-repository.js` + `routes.js` | Unitarias del servicio · TC-001, TC-002 (API) |
| **RF-13** | `registration-rules.js` (normalización) + `users-repository.js` | Unitarias + propiedad de idempotencia · TC-005, TC-011, TC-018, TC-019, TC-039 |
| **RF-14** | `register-user.js` (repositorio no llamado con errores) | Unitarias del servicio · TC-025 |
| **RF-15** | `users-repository.js` (2627/2601) + `register-user.js` (409) | Unitarias del servicio con repositorio falso · TC-023, TC-024, TC-027 |
| **RF-16** | `registration-rules.js` (email en minúsculas) | Unitarias · TC-009 |
| **RF-17** | `users-repository.js` + restricción `UNIQUE` | TC-026 (API, concurrente) |
| **RF-18** | `frontend/app.js`, `frontend/index.html`, `mobile/App.js` + copias del módulo | Prueba de igualdad de copias · TC-028, TC-029, TC-031, TC-033, TC-035 (E2E) |
| **RF-19** | `frontend/app.js` (409 → campo email) | TC-030 (E2E web) |
| **RF-20** | `mobile/App.js` (409 → alerta) | TC-032 (móvil) |
| **RF-21** | `frontend/app.js`, `mobile/App.js` (otros estados) | TC-034 (E2E web y móvil) |
| **RF-22** | `frontend/app.js`, `mobile/App.js` (fallo de red) | TC-036 (E2E web y móvil) |
| **RF-23** | `frontend/app.js`, `frontend/index.html`, `mobile/App.js` (201) | TC-037 (E2E web y móvil) |
| **RF-24** | `register-user.js` (lectura solo de los 10 campos) | Unitarias del servicio · TC-038 |

**Revisión final del Constitution Check (después del diseño):** PASA. I–II ☑ · III ☑ con la excepción justificada de interfaz · IV ☑ · V ☑ (24/24 RF con componente y prueba) · VI ☑ · VII ☑ (0 dependencias nuevas) · VIII ☑ (clientes solo vía API, SQL parametrizado, 0 cambios de esquema) · IX ☑ (sin secretos nuevos; el preexistente queda como riesgo) · X ☑ (un módulo copiado, sin herramientas nuevas).
