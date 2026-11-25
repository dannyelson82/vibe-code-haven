#!/bin/bash
# Runs as claude under supervisor: Ollama on :11434 (tailnet and the private Docker network only; the
# container has no port mappings). Models live on the ai-models share. VIBE_OLLAMA=0 turns it off.
if [ "${VIBE_OLLAMA:-1}" = "0" ] || ! command -v ollama >/dev/null 2>&1; then exec sleep infinity; fi
export HOME=/home/claude OLLAMA_HOST=0.0.0.0:11434
export OLLAMA_MODELS="${OLLAMA_MODELS:-$([ -d /ai-models ] && echo /ai-models/ollama || echo "$HOME/.ollama/models")}"
exec ollama serve
