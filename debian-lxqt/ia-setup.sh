#!/bin/sh
# Download and verify the local AI model. Safe to run multiple times. Needs internet.
set -eu
echo "Baixando o modelo de IA local (MiniCPM-V 4.7 1B, cerca de 670 MB)..."
echo "Isso so precisa ser feito uma vez. Precisa de internet."
if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 nao encontrado." >&2
  exit 1
fi
# Prefer running as the model user via systemd when possible.
if command -v systemctl >/dev/null 2>&1 && systemctl list-unit-files | grep -q xorriso-model-provision; then
  echo "Iniciando o download..."
  sudo systemctl start xorriso-model-provision.service
  sudo systemctl status xorriso-model-provision.service --no-pager || true
  echo "Quando terminar, use: ia"
  exit 0
fi
# Fallback: run directly.
/usr/bin/python3 /usr/local/libexec/xorriso/model-provision.py
echo "Modelo pronto. Agora pode usar o comando: ia"
