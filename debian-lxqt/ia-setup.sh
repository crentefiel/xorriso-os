#!/bin/sh
# Choose and download a local AI model. Needs internet.
set -eu
echo "Escolha e instale o modelo de IA local."
if [ "$(id -u)" -ne 0 ]; then
  exec sudo "$0" "$@"
fi
exec /usr/bin/python3 /usr/local/libexec/xorriso/ia-choose.py
