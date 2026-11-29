#!/bin/sh
# Terminal assistant. Uses the local llama-server.
set -eu
cfg="${HOME}/.config/aichat"
mkdir -p "$cfg"
if [ ! -f "$cfg/config.yaml" ]; then
  cp /usr/local/share/xorriso/aichat/config.yaml "$cfg/config.yaml"
fi

# Model must be downloaded.
if [ ! -f /var/lib/xorriso-model/model.json ]; then
  echo "O modelo de IA ainda nao foi baixado." >&2
  echo "Rode primeiro: ia-setup" >&2
  exit 1
fi

echo "Carregando a IA local. A primeira vez pode levar 1 a 2 minutos."

# Start the server. Prefer systemd; fall back to direct start.
if ! curl -sf --max-time 1 http://127.0.0.1:8080/v1/models >/dev/null 2>&1; then
  systemctl start --no-block xorriso-model.service >/dev/null 2>&1 || true
  sleep 3
  if ! curl -sf --max-time 1 http://127.0.0.1:8080/v1/models >/dev/null 2>&1; then
    echo "Servico nao subiu. Iniciando o servidor direto..."
    if [ -x /opt/xorriso/llama-server ] && [ -r /var/lib/xorriso-model/model.json ]; then
      nohup /usr/bin/python3 /usr/local/libexec/xorriso/run-model.py >/tmp/xorriso-model.log 2>&1 &
      echo "Servidor iniciado em segundo plano. Log: /tmp/xorriso-model.log"
    else
      echo "Nao consegui iniciar o servidor. Verifique /var/lib/xorriso-model/" >&2
    fi
  fi
fi

i=0
while [ "$i" -lt 300 ]; do
  if curl -sf --max-time 2 http://127.0.0.1:8080/v1/models >/dev/null 2>&1; then
    break
  fi
  i=$((i + 1))
  if [ $((i % 15)) -eq 0 ]; then
    printf 'ainda carregando... (%ss)\n' "$i"
  fi
  sleep 1
done
if ! curl -sf --max-time 2 http://127.0.0.1:8080/v1/models >/dev/null 2>&1; then
  echo "A IA ainda nao respondeu em 127.0.0.1:8080." >&2
  echo "Log: /tmp/xorriso-model.log" >&2
  exit 1
fi
if [ "$#" -gt 0 ]; then
  exec /usr/local/bin/aichat "$@"
fi
echo "xorriso IA. Escreva sua mensagem. A resposta aparece abaixo."
echo "A primeira frase pode demorar. Ctrl+C sai."
while true; do
  printf 'voce> '
  IFS= read -r task || exit 0
  [ -n "$task" ] || continue
  /usr/local/bin/aichat "Responda em portugues, curto e direto. Nao repita letras. Nao invente comando de terminal.

Pessoa: $task" || echo "A IA nao respondeu. Espere um pouco e tente de novo." >&2
  printf '\n'
done
