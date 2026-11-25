# Plan de implementación — [SPEC-NNN] <Título>

**Basado en:** [spec.md](spec.md) · [qa-review.md](qa-review.md) · [constitución](../../.adeva/memory/constitution.md)
**Fecha:** <AAAA-MM-DD>

> Describe el CÓMO sin código fuente. Cada decisión lleva su justificación y la alternativa descartada.

## 1. Contexto técnico
| Aspecto | Valor |
| :--- | :--- |
| **Lenguaje / versión** | <...> |
| **Dependencias principales** | <...> |
| **Almacenamiento** | <...> |
| **Pruebas** | <...> |
| **Plataforma objetivo** | <...> |
| **Restricciones** | <rendimiento, seguridad, normativas> |
| **Contexto del sistema** | [contexts/SYSTEM_CONTEXT.md](../../contexts/SYSTEM_CONTEXT.md) |

## 2. Constitution Check (GATE)
> Debe pasar antes de diseñar. Se revisa de nuevo al terminar la sección 5.

| Principio | Cumple | Nota |
| :--- | :---: | :--- |
| I. La spec manda | ☐ | |
| II. Separación QUÉ / CÓMO | ☐ | |
| III. Test-First | ☐ | |
| IV. Una tarea a la vez | ☐ | |
| V. Trazabilidad total | ☐ | |
| VI. Cambio controlado | ☐ | |
| VII–IX. Principios del proyecto | ☐ | |
| X. Simplicidad | ☐ | |

**Resultado:** <PASA · FALLA (ver Complexity Tracking)>

## 3. Investigación
<!-- Una entrada por incógnita técnica. -->
- **Incógnita:** <...> · **Decisión:** <...> · **Razón:** <...> · **Alternativas evaluadas:** <...>

## 4. Componentes afectados
| Repositorio / módulo | Tipo de cambio |
| :--- | :--- |
| <...> | <nuevo / modificado> |

## 5. Diseño
### 5.1. Modelo de datos
<Entidades, campos, relaciones, reglas de validación, transiciones de estado.>

### 5.2. Contratos / interfaces
<Operaciones expuestas, entradas, salidas, errores. Sin código.>

### 5.3. Flujo principal
<Secuencia de interacción entre componentes.>

## 6. Decisiones técnicas
### Decisión 1: <Título>
- **Justificación:** <...>
- **Alternativa descartada:** <...> — <por qué>

## 7. Estrategia de pruebas
- **Unitarias:** <...>
- **Valores límite:** <extremos del dominio de la spec y del tipo de dato>
- **Diferenciales / por propiedades:** <oráculo o propiedad, generador de entradas y volumen; o N/A con razón (la spec no promete exactitud ni rangos abiertos)>
- **Integración / contrato:** <...>
- **Funcionales ADEVA:** <API (curl) · E2E web (Playwright MCP) · móvil (Maestro)>
- **No funcionales ADEVA:** <rendimiento / carga, si aplica>
- **Datos de prueba ADEVA:** <tablas y volúmenes>
- **Cobertura adicional (`dev.test-generator`):** <código existente a cubrir, o N/A>
- **Puerta de seguridad:** <secret-scanning + security-gate; sast-llm si el código usa un LLM, o N/A con razón>

**Herramientas ADEVA** (según la verificación de `.adeva/adeva-tools.md`):

| Capacidad | Suite | Proveedor previsto |
| :--- | :--- | :--- |
| <`qa.api-testing`…> | <QA · DEV · DevSecOps> | <mcp · manual · no incluida en el plan (seguridad, E2E, móvil)> |

## 8. Riesgos y despliegue
- **Orden de despliegue:** <...>
- **Riesgos:** <...>

## 9. Complexity Tracking
<!-- Solo si el Constitution Check falla. -->
| Violación | Por qué se necesita | Alternativa simple descartada porque |
| :--- | :--- | :--- |

## 10. Matriz de trazabilidad
| RF | Componente | Prueba prevista |
| :--- | :--- | :--- |
| **RF-01** | <...> | <...> |
