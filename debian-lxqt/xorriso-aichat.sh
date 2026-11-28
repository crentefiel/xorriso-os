#!/bin/sh
# Terminal assistant. Uses the local llama-server; asks before each command.
set -eu
cfg="${HOME}/.config/aichat"
mkdir -p "$cfg"
if [ ! -f "$cfg/config.yaml" ]; then
  cp /usr/local/share/xorriso/aichat/config.yaml "$cfg/config.yaml"
fi

# Model must be downloaded after install.
if [ ! -f /var/lib/xorriso-model/model.json ] && [ ! -f /usr/share/xorriso/models/model.json ]; then
  echo "O modelo de IA ainda nao foi baixado." >&2
  echo "Rode primeiro: ia-setup (ou sudo ia-setup se pedir senha)" >&2
  echo "(baixa cerca de 670 MB uma vez, precisa de internet)" >&2
  exit 1
fi

echo "Carregando a IA local. A primeira vez pode levar 1 a 2 minutos."
systemctl start --no-block xorriso-model.service >/dev/null 2>&1 || true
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
  echo "Veja o motivo com: systemctl status xorriso-model --no-pager" >&2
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
