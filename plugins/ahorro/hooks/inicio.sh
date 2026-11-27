#!/usr/bin/env bash
# Al iniciar (o reanudar/compactar) la sesion: lo que YA se sabe, en pocas lineas, para no gastar tokens descubriendolo.
# Todo lo que imprime este script lo lee Claude como contexto. Mantenerlo corto.
cd "${CLAUDE_PROJECT_DIR:-$PWD}" 2>/dev/null || exit 0
# Sesion con varios repositorios (la carpeta de trabajo los contiene): usar el primero que tenga CLAUDE.md
if [ ! -f CLAUDE.md ] && ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  for d in */; do
    if [ -d "$d.git" ] && [ -f "${d}CLAUDE.md" ]; then
      echo "[ahorro] Repositorios en la carpeta: $(for r in */; do [ -d "$r.git" ] && printf '%s ' "${r%/}"; done)"
      cd "$d" || exit 0; break
    fi
  done
fi
echo "[ahorro] Contexto inicial (plugin ahorro):"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  rama=$(git branch --show-current 2>/dev/null)
  echo "- Rama: ${rama:-(sin rama)} · cambios sin commit: $(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
  echo "- Últimos commits:"; git log --oneline -5 2>/dev/null | sed 's/^/    /'
fi
if [ -f CLAUDE.md ]; then
  t=$(wc -c < CLAUDE.md | tr -d ' ')
  echo "- CLAUDE.md: ${t} bytes$( [ "$t" -gt 12000 ] && echo ' (GRANDE: mover lo viejo a un historial; se carga en cada sesión)')"
else
  echo "- Sin CLAUDE.md en esta rama: si el proyecto se va a trabajar varias veces, crear uno CORTO (skill auditar-contexto)."
fi
[ -d .claude/skills ] && echo "- Skills del proyecto: $(ls .claude/skills 2>/dev/null | tr '\n' ' ')"
[ -d .claude/agents ] && echo "- Agentes del proyecto: $(ls .claude/agents 2>/dev/null | sed 's/\.md$//' | tr '\n' ' ')"
herr=$(ls tools/indice_* tools/*indice* 2>/dev/null | sort -u | tr '\n' ' ')
[ -n "$herr" ] && echo "- Índices para buscar sin leer archivos enteros: $herr"
for m in .claude/memoria.md docs/memoria.md; do
  [ -f "$m" ] && { echo "- Memoria del proyecto ($m):"; head -c 3000 "$m" | sed 's/^/    /'; break; }
done
cat <<'TXT'
Reglas de ahorro (siempre):
1. No re-leer lo que ya está en la conversación ni re-derivar decisiones ya tomadas.
2. Buscar antes de abrir (grep / índices / git log); leer solo el rango de líneas necesario.
3. Agrupar comandos independientes en una sola llamada; scripts cortos en vez de muchas ediciones.
4. Subagentes solo para búsquedas amplias o revisiones; nunca para lo que ya se sabe.
5. Respuestas breves; sin repetir el pedido ni narrar lo que se va a hacer.
6. Conversación muy larga o tema nuevo: sugerir /compact (mismo tema) o /clear (tema nuevo).
TXT
exit 0
