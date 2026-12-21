#!/usr/bin/env bash
set -euo pipefail

HOST="beam-workshop.github.io"
BASE_URL="https://beam-workshop.github.io/beam-workshop-2027"
KEY="4f8b92c1e6d34a70b5819c2e7d04f6a3"
KEY_URL="${BASE_URL}/${KEY}.txt"

echo "Checking that IndexNow key is live at ${KEY_URL} ..."
HTTP_CODE="$(curl -s -o /dev/null -w "%{http_code}" "${KEY_URL}")"
if [[ "${HTTP_CODE}" != "200" ]]; then
  echo "Key file returned HTTP ${HTTP_CODE}. Push and wait for GitHub Pages deployment before submitting." >&2
  exit 1
fi

echo "Submitting URLs to IndexNow (Bing, ChatGPT Search, Copilot, DuckDuckGo, Yandex, Seznam, Naver) ..."
RESPONSE_CODE="$(curl -s -o /dev/stderr -w "%{http_code}" \
  -X POST "https://api.indexnow.org/indexnow" \
  -H "Content-Type: application/json; charset=utf-8" \
  -d "{
    \"host\": \"${HOST}\",
    \"key\": \"${KEY}\",
    \"keyLocation\": \"${KEY_URL}\",
    \"urlList\": [
      \"${BASE_URL}/\",
      \"${BASE_URL}/sitemap.xml\",
      \"${BASE_URL}/llms.txt\"
    ]
  }")"

echo ""
echo "IndexNow HTTP response: ${RESPONSE_CODE} (200/202 = accepted)"
if [[ "${RESPONSE_CODE}" != "200" && "${RESPONSE_CODE}" != "202" ]]; then
  exit 1
fi
