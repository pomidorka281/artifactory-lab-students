#!/usr/bin/env bash
# Скачивает и распаковывает последнюю версию myapp.
set -euo pipefail

PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
REPO="myapp-local"
ART_URL="${ART_URL:-http://localhost:8081/artifactory}"

listing=$(curl -fsS -u "admin:$PASSWORD" "$ART_URL/api/storage/$REPO/myapp/")
latest=$(jq -r '.children[]? | select(.folder) | .uri | select(test("^/[0-9]+[.][0-9]+[.][0-9]+$")) | ltrimstr("/")' <<< "$listing" | sort -V | tail -n 1)
if [[ -z "$latest" ]]; then
  echo "В $REPO нет версий myapp" >&2
  exit 1
fi
echo "Последняя версия: $latest"

file="myapp-$latest.tar.gz"
archive=$(mktemp "./.${file}.XXXXXX")
trap 'rm -f "$archive"' EXIT
curl -fsS -u "admin:$PASSWORD" -o "$archive" "$ART_URL/$REPO/myapp/$latest/$file"

mkdir -p deploy
tar -xzf "$archive" -C deploy
echo "Развёрнута версия: $(cat deploy/VERSION)"
