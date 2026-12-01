#!/usr/bin/env bash

set -euo pipefail

REPO="https://github.com/thaylaaf/chartbrew.git"
BRANCH="customizacao-cliente"
INSTALL_DIR="${HOME}/habitadata"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IAC_DIR="$(dirname "$SCRIPT_DIR")"

echo "Iniciando a instalação do HabitaData"

for cmd in git docker openssl python3; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Dependência ausente: $cmd"
        exit 1
    fi
done

docker compose version
docker info >/dev/null

if [ ! -d "$INSTALL_DIR" ]; then
    git clone \
        --branch "$BRANCH" \
        --single-branch \
        "$REPO" "$INSTALL_DIR"
fi

cd "$INSTALL_DIR"

if [ ! -f .env ]; then
    umask 077
    cp .env-template .env

    python3 - "$IAC_DIR/.env.example" <<'PY'
import sys
import secrets
from pathlib import Path

env = Path(".env")
config = Path(sys.argv[1])

values = {}

for line in config.read_text().splitlines():
    if line.strip() and not line.startswith("#") and "=" in line:
        key, value = line.split("=", 1)
        values[key] = value

values["CB_DB_PASSWORD"] = secrets.token_hex(24)
values["CB_REDIS_PASSWORD"] = secrets.token_hex(24)
values["CB_SECRET"] = secrets.token_hex(32)
values["CB_ENCRYPTION_KEY"] = secrets.token_hex(32)

lines = []

for line in env.read_text().splitlines():
    key = line.split("=", 1)[0]
    if key in values:
        lines.append(f"{key}={values.pop(key)}")
    else:
        lines.append(line)

for key, value in values.items():
    lines.append(f"{key}={value}")

env.write_text("\n".join(lines) + "\n")
PY

    chmod 600 .env
fi

docker compose -f docker-compose-postgres.yml config --quiet

docker compose -f docker-compose-postgres.yml up -d --build

docker compose -f docker-compose-postgres.yml ps

echo "Inicialização dos containers solicitada."
echo "Confira a disponibilidade da aplicação."
echo "Acesso previsto: http://10.12.20.2:4018"