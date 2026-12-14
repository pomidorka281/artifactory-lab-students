#!/usr/bin/env bash
# checked-upload.sh — загрузка с проверкой контрольной суммы на приёме
ARCHIVE="myapp-1.0.1.tar.gz"

if [ "$#" -gt 0 ]; then
  SUM="$1"
else
  CHECKSUM_OUTPUT=$(shasum -a 256 "$ARCHIVE") || exit 1
  SUM="${CHECKSUM_OUTPUT%% *}"
fi

curl -u admin \
  -H "X-Checksum-Sha256:$SUM" \
  -T "$ARCHIVE" \
  -w "\nHTTP-код: %{http_code}\n" \
  http://localhost:8081/artifactory/myapp-local/myapp/1.0.1-checked/myapp-1.0.1.tar.gz
