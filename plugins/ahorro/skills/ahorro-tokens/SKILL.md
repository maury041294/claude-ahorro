---
name: ahorro-tokens
description: Reglas para trabajar con menos tokens en cualquier proyecto (leer, buscar, editar, delegar, responder y cuándo compactar). Úsala al empezar una tarea grande, cuando la conversación ya es larga, antes de leer archivos grandes o lanzar subagentes, y cuando el usuario pida ahorrar tokens o trabajar más eficiente.
---

# Ahorro de tokens

El costo de una sesión lo pagan, sobre todo, el contexto que se arrastra (todo lo leído vuelve en cada turno) y los turnos de más.
Leer menos, en menos turnos, sin repetir.

## 1. Antes de leer
- ¿Ya está en la conversación (o en el resumen tras compactar)? Usarlo; no volver a abrir el archivo.
- Buscar primero: `grep -n`, índices del proyecto (`tools/indice_*`), `git log -S`/`git grep`. Abrir solo el rango que hace falta (`sed -n 120,180p` o Read con offset/limit).
- Archivos enormes (> 2 000 líneas, JSON, logs): nunca enteros. Contar, filtrar, resumir con un script.
- Binarios del usuario (xlsx, pdf): extraer solo lo necesario con un script; no volcar todo.

## 2. Al actuar
- Varias consultas independientes → una sola llamada (o varias en paralelo en el mismo turno).
- Cambios mecánicos en varios archivos → un script corto (python/sed) con verificación (`assert count == 1`), no diez ediciones.
- No releer un archivo para "comprobar" una edición que no dio error.
- Validar con la herramienta del proyecto (lint/revisor) en vez de razonar línea por línea.

## 3. Delegar (subagentes)
- Sí: búsquedas amplias en muchos archivos, revisión independiente de un diff, investigación web.
- No: lo que ya se sabe, tareas de 1–2 comandos, o si después hay que releer todo lo que el subagente vio.
- Pedirle una respuesta corta y concreta (lista de hallazgos con archivo:línea), no un volcado.

## 4. Responder
- Breve: resultado, lo que falta y la siguiente acción. Sin repetir el pedido ni narrar pasos.
- Tablas o listas cortas en vez de párrafos largos.

## 5. Memoria del proyecto (lo que se sabe entre chats)
- `CLAUDE.md` CORTO (< ~12 KB): estado actual, decisiones vigentes, reglas, herramientas. Lo viejo → `docs/historial/` (se busca con grep, no se carga).
- `.claude/memoria.md` (opcional): 20–40 líneas de lo esencial; el plugin lo inyecta al iniciar.
- Al terminar algo importante: actualizar esas 2–3 líneas en vez de explicarlo de nuevo en el próximo chat.

## 6. Conversación larga
- El plugin avisa cuando la transcripción pasa de AHORRO_LIMITE_KB (1 500 KB por defecto).
- Mismo tema → `/compact` (conserva un resumen). Tema nuevo → `/clear` o chat nuevo.
- Antes de compactar: dejar en CLAUDE.md / memoria lo que no debe perderse.

## 7. Elegir el modelo / esfuerzo
- Tareas mecánicas o búsquedas: modelo rápido o subagente barato.
- Diseño, depuración difícil o código que no se puede probar: modelo fuerte, pero con contexto mínimo.
