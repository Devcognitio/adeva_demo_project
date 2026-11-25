# [SPEC-NNN] <Título descriptivo>

| Campo | Valor |
| :--- | :--- |
| **Work item** | <ID en Jira / Azure DevOps / GitHub o N/A> |
| **Estado** | Borrador |
| **Autor** | <Nombre> |
| **Creada** | <AAAA-MM-DD> |
| **Aprobada** | <AAAA-MM-DD o pendiente> |
| **Historia ADEVA** | <ruta en approved/user-story/ o pendiente> |

> Solo el QUÉ y el POR QUÉ. No se mencionan frameworks, endpoints, tablas ni código.
> Máximo 3 marcadores `[NEEDS CLARIFICATION: pregunta]`; el resto se resuelve con suposiciones documentadas.

## 1. Contexto y problema de negocio
<Qué dolor de negocio existe y por qué se necesita esta solución.>

## 2. Actores
- **<Actor 1>:** <Rol y objetivo>

## 3. Historias de usuario (priorizadas)

<!-- Cada historia debe poder probarse y entregarse de forma independiente. P1 = MVP. -->

### US1 — <Título> (Prioridad: P1)
Como <actor>, quiero <capacidad>, para <beneficio>.

**Escenarios de aceptación:**
1. **Dado** <estado inicial>, **cuando** <acción>, **entonces** <resultado>.

### US2 — <Título> (Prioridad: P2)
...

## 4. Requisitos funcionales (sintaxis EARS)

<!--
- Ubiquitous:         El sistema debe <acción>.
- Event-driven:       Cuando <evento>, el sistema debe <acción>.
- State-driven:       Mientras <estado>, el sistema debe <acción>.
- Unwanted behavior:  Si <condición de error>, el sistema debe <acción>.
- Optional:           Donde <característica opcional>, el sistema debe <acción>.
-->

- **RF-01 (Ubiquitous) [US1]:** El sistema debe ...
- **RF-02 (Event-driven) [US1]:** Cuando ..., el sistema debe ...
- **RF-03 (Unwanted behavior) [US2]:** Si ..., el sistema debe ...

## 5. Entidades clave
- **<Entidad>:** <Qué representa, atributos de negocio, relaciones. Sin tipos de datos ni tablas.>

## 6. Casos límite (perspectiva de negocio)
<!-- Incluye el mínimo y el máximo de cada dato y qué pasa fuera de ellos. Nada de "sin tope" sin un rango o un comportamiento definido. -->
1. <Caso límite>

## 7. Criterios de éxito (medibles y agnósticos de tecnología)
- **SC-01:** <Ej.: el usuario completa el registro en menos de 2 minutos.>

## 8. Suposiciones
- <Suposición documentada cuando la entrevista no la resolvió>

## 9. Fuera de alcance
- <Lo que esta funcionalidad NO hace, a propósito>

## 10. Criterios de finalización
- [ ] **CF-01:** <Criterio observable>

## Clarifications
<!-- /adeva-clarify agrega aquí: ### Sesión AAAA-MM-DD · - P: ... → R: ... -->
