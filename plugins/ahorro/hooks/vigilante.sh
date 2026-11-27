#!/usr/bin/env bash
# En cada peticion: un recordatorio de una linea y, si la conversacion ya es larga, un aviso para compactar.
# Lee el JSON del hook por stdin (trae transcript_path). Sin dependencias: solo bash, sed y wc.
entrada=$(cat)
ruta=$(printf '%s' "$entrada" | sed -n 's/.*"transcript_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
ruta=${ruta//\\\\/\\}
tam=0
if [ -n "$ruta" ] && [ -f "$ruta" ]; then
  # solo lo escrito despues del ultimo /compact (lo anterior ya no esta en el contexto)
  desde=$(grep -n -e '"compact_boundary"' -e '"isCompactSummary":true' "$ruta" 2>/dev/null | tail -1 | cut -d: -f1)
  tam=$(tail -n +"${desde:-1}" "$ruta" | wc -c | tr -d ' ')
fi
limite=${AHORRO_LIMITE_KB:-1500}
msg="[ahorro] Usar lo ya sabido; buscar antes de abrir; leer rangos; respuesta breve."
if [ "$tam" -gt $((limite * 1024)) ]; then
  msg="$msg Conversación larga ($((tam / 1024)) KB): al terminar esta tarea, sugerir al usuario /compact (mismo tema) o /clear (tema nuevo)."
fi
echo "$msg"
exit 0
