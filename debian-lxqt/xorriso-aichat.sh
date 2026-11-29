#!/bin/sh
# Terminal assistant. Uses an OpenAI-compatible API (or local llama-server).
set -eu
cfg="${HOME}/.config/aichat"
mkdir -p "$cfg"
envfile="${HOME}/.config/xorriso/ia.env"

# Load API config if present
if [ -f "$envfile" ]; then
  # shellcheck disable=SC1090
  . "$envfile"
fi

api_base="${IA_API_BASE:-}"
api_key="${IA_API_KEY:-local}"
api_model="${IA_MODEL:-}"

# If no API configured, offer local model or tell the user how to configure.
if [ -z "$api_base" ]; then
  if [ -f /var/lib/xorriso-model/model.json ]; then
    api_base="http://127.0.0.1:8080/v1"
    api_model="${api_model:-MiniCPM-V-4.7-1B}"
    echo "Usando modelo local. Para trocar para uma API, rode: ia-config"
    # Try to start local server if needed
    if ! curl -sf --max-time 1 "$api_base/models" >/dev/null 2>&1; then
      systemctl start --no-block xorriso-model.service >/dev/null 2>&1 || true
      sleep 2
      if ! curl -sf --max-time 1 "$api_base/models" >/dev/null 2>&1; then
        nohup /usr/bin/python3 /usr/local/libexec/xorriso/run-model.py >/tmp/xorriso-model.log 2>&1 &
      fi
    fi
  else
    echo "Nenhuma IA configurada." >&2
    echo "Rode: ia-config" >&2
    echo "  (aponta para Groq, OpenRouter, Together, Ollama, etc.)" >&2
    exit 1
  fi
fi

# Write aichat config for this session
cat > "$cfg/config.yaml" <<YAML
model: custom:${api_model}
temperature: 0.4
stream: true
save: false
function_calling: false
clients:
  - type: openai-compatible
    name: custom
    api_base: ${api_base}
    api_key: ${api_key}
    models:
      - name: ${api_model}
        max_input_tokens: 8192
YAML

if [ "$#" -gt 0 ]; then
  exec /usr/local/bin/aichat "$@"
fi
echo "xorriso IA (${api_model}). Escreva sua mensagem. Ctrl+C sai."
while true; do
  printf 'voce> '
  IFS= read -r task || exit 0
  [ -n "$task" ] || continue
  /usr/local/bin/aichat "Responda em portugues, curto e direto.

Pessoa: $task" || echo "A IA nao respondeu. Verifique o endpoint e a chave." >&2
  printf '\n'
done
