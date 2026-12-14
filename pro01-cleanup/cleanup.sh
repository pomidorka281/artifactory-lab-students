#!/usr/bin/env bash
# Оставляет две последние версии myapp.
set -euo pipefail

PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
REPO="myapp-local"
ART_URL="${ART_URL:-http://localhost:8081/artifactory}"
KEEP=2

listing=$(curl -fsS -u "admin:$PASSWORD" "$ART_URL/api/storage/$REPO/myapp/")
versions=$(jq -r '.children[]? | select(.folder) | .uri | select(test("^/[0-9]+[.][0-9]+[.][0-9]+$")) | ltrimstr("/")' <<< "$listing" | sort -V)
total=$(printf '%s\n' "$versions" | awk 'NF { count++ } END { print count + 0 }')
echo "Найдено версий: $total, оставляем последние $KEEP"

if (( total <= KEEP )); then
  exit 0
fi

to_delete=$(printf '%s\n' "$versions" | head -n "$((total - KEEP))")
while IFS= read -r version; do
  curl -fsS -u "admin:$PASSWORD" -X DELETE -o /dev/null "$ART_URL/$REPO/myapp/$version/"
  echo "Удалено: $version"
done <<< "$to_delete"
