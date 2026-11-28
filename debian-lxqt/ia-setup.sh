#!/bin/sh
# Download and verify the local AI model after installation.
# Safe to run multiple times. Needs internet.
set -eu
echo "Baixando o modelo de IA local (MiniCPM-V 4.7 1B, cerca de 670 MB)..."
echo "Isso so precisa ser feito uma vez. Precisa de internet."
if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 nao encontrado." >&2
  exit 1
fi
# Run provision as the model user if possible, otherwise as current user with warning.
if id xorriso-model >/dev/null 2>&1; then
  if [ "$(id -u)" -eq 0 ]; then
    su -s /bin/sh xorriso-model -c "/usr/bin/python3 /usr/local/libexec/xorriso/model-provision.py"
  else
    # Try with systemd so it runs as the right user.
    if command -v systemctl >/dev/null 2>&1; then
      echo "Iniciando o download via servico..."
      systemctl start xorriso-model-provision.service || true
      systemctl status xorriso-model-provision.service --no-pager || true
      exit 0
    fi
    echo "Rode como root ou aguarde o servico de provisionamento." >&2
    exit 1
  fi
else
  /usr/bin/python3 /usr/local/libexec/xorriso/model-provision.py
fi
echo "Modelo pronto. Agora pode usar o comando: ia"
