#!/usr/bin/env bash
# Упаковывает myapp и публикует архив.
set -euo pipefail

VERSION="${1:?Использование: ./publish.sh <версия>}"
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
REPO="myapp-local"
ART_URL="${ART_URL:-http://localhost:8081/artifactory}"
ART_NAME="myapp-$VERSION.tar.gz"

if [[ ! -f myapp/VERSION || $(cat myapp/VERSION) != "$VERSION" ]]; then
  echo "Ошибка публикации: версия $VERSION не подготовлена в myapp/VERSION" >&2
  exit 1
fi

tar -czf "$ART_NAME" -C myapp .

CODE=$(curl -sS -u "admin:$PASSWORD" -o /dev/null -w "%{http_code}" \
  -T "$ART_NAME" "$ART_URL/$REPO/myapp/$VERSION/$ART_NAME")

if [[ "$CODE" == "201" ]]; then
  echo "Опубликовано: $REPO/myapp/$VERSION/$ART_NAME"
else
  echo "Ошибка публикации: HTTP $CODE" >&2
  exit 1
fi
