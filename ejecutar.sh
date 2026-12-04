#!/bin/bash
# ============================================================
# ejecutar.sh - Lo que la Mac ejecuta cada mañana a las 8:00.
# Entra a la carpeta del agente y corre agente.py con la
# "caja de herramientas" (.venv), anotando todo en agente.log.
# ============================================================

# Carpeta del agente (ruta completa, porque el programa automático
# no sabe en qué carpeta está).
cd /Users/shere/agentes/Agente_Noticias || exit 1

# Anotamos la fecha y hora de cada ejecución en el registro.
echo "=== $(date '+%Y-%m-%d %H:%M:%S') ===" >> agente.log

# Ejecutamos el agente con el Python de la caja .venv y guardamos
# lo que imprima (y los errores) en agente.log.
/Users/shere/agentes/Agente_Noticias/.venv/bin/python agente.py >> agente.log 2>&1
