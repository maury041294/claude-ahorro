---
name: auditar-contexto
description: Revisa un proyecto o rama y propone cómo gastar menos tokens en cada chat (tamaño de CLAUDE.md, archivos que conviene indexar, skills, memoria, historial). Úsala cuando el usuario pida optimizar el contexto, preparar una rama nueva para trabajar con Claude, o con /ahorro:auditar-contexto.
---

# Auditar el contexto de un proyecto

Objetivo: que cada chat nuevo arranque sabiendo lo esencial sin leer de más.

## Pasos (con pocos comandos)
1. Un solo comando de inventario:
   `wc -c CLAUDE.md 2>/dev/null; ls .claude .claude/skills .claude/agents 2>/dev/null; git branch --show-current; git ls-files | wc -l; git ls-files | xargs -d '\n' wc -c 2>/dev/null | sort -n | tail -15`
2. Diagnóstico en una tabla corta:
   | Punto | Estado | Acción |
   - CLAUDE.md: ¿existe? ¿< 12 KB? ¿tiene estado actual, decisiones y reglas, sin historia vieja?
   - Archivos grandes que se leen seguido: ¿hay índice/buscador (p. ej. `tools/indice_*`)?
   - Historial: ¿lo viejo está fuera de CLAUDE.md (`docs/historial/`)?
   - Skills/agentes del proyecto: ¿cubren las tareas repetidas?
   - `.claude/memoria.md`: ¿existe con lo esencial (20–40 líneas)?
3. Proponer los cambios (máximo 5, ordenados por ahorro). Pedir confirmación antes de mover o borrar contenido.
4. Si el usuario aprueba: aplicar con un script, mostrar tamaños antes/después y hacer commit en la rama actual.

## Plantilla de CLAUDE.md corto
```
# <Proyecto> — contexto
Usuario/entorno: …  · Idioma y estilo de respuesta: …
## Herramientas (usarlas siempre)
## Estado actual (1–3 líneas por componente)
## Decisiones vigentes / esperan decisión
## Reglas de trabajo
Historial: docs/historial/… (buscar con grep, no leer entero)
```
