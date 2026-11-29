#!/bin/sh
# Configure an OpenAI-compatible API for the ia command.
set -eu
cfgdir="${HOME}/.config/xorriso"
mkdir -p "$cfgdir"
envfile="$cfgdir/ia.env"

echo "Configurar IA (API compativel com OpenAI)"
echo "Exemplos de endpoint:"
echo "  Groq:       https://api.groq.com/openai/v1"
echo "  OpenRouter: https://openrouter.ai/api/v1"
echo "  Together:   https://api.together.xyz/v1"
echo "  Ollama:     http://127.0.0.1:11434/v1"
echo "  Local:      http://127.0.0.1:8080/v1"
echo
printf "Endpoint (api_base): "
read -r base
printf "API key (ou 'local' se nao precisar): "
read -r key
printf "Nome do modelo (ex: llama-3.1-8b-instant, gpt-4o-mini): "
read -r model

if [ -z "$base" ] || [ -z "$model" ]; then
  echo "Endpoint e modelo sao obrigatorios." >&2
  exit 1
fi
[ -n "$key" ] || key="local"

cat > "$envfile" <<ENV
IA_API_BASE=$base
IA_API_KEY=$key
IA_MODEL=$model
ENV
chmod 600 "$envfile"
echo "Salvo em $envfile"
echo "Agora rode: ia"
