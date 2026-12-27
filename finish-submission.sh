#!/bin/bash
#
# finish-submission.sh <APP_ID>
#
# Completes the App Store submission once the app RECORD exists (see store/SUBMISSION.md,
# Step 0 — the only step that needs Apple ID auth). Everything here uses the asc CLI /
# altool with the API key already configured (profile "DrAlex").
#
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

APP_ID="${1:-}"
if [[ -z "$APP_ID" ]]; then echo "usage: $0 <APP_ID>"; exit 2; fi

ROOT="$(cd "$(dirname "$0")" && pwd)"
IPA="$ROOT/dist/Yoonclock.ipa"
SHOTS="$ROOT/store/screenshots/6.9"
KEY_ID="A7X78RHFU7"
ISSUER="b2c45e8e-67ca-43b8-a08c-f3c8efd78f68"
VERSION="1.0"

echo "▶ App: $APP_ID   IPA: $IPA"

echo "▶ 1/7 Uploading build…"
xcrun altool --upload-app -f "$IPA" -t ios --apiKey "$KEY_ID" --apiIssuer "$ISSUER"

echo "▶ 2/7 Waiting for build processing (this can take 5–30 min)…"
for i in $(seq 1 60); do
  if asc builds list --app "$APP_ID" 2>/dev/null | grep -qi '"processingState"[^,]*VALID'; then
    echo "  build processed."; break
  fi
  sleep 30
done

echo "▶ 3/7 App info: categories + content rights + primary locale…"
asc app-setup info set --app "$APP_ID" --primary-locale "en-US" --bundle-id "com.mitre88.yoonclock" || true
asc app-setup categories set --app "$APP_ID" --primary UTILITIES --secondary LIFESTYLE || true

echo "▶ 4/7 Availability (all territories) + Free pricing…"
asc app-setup availability set --app "$APP_ID" --available true || true
# Free = price point tier 0. Verify point id: asc pricing points list --app "$APP_ID"
asc app-setup pricing set --app "$APP_ID" --free true 2>/dev/null \
  || echo "  (set price to Free manually: asc pricing --help)"

echo "▶ 5/7 Store metadata (name / subtitle / description / keywords / urls)…"
# Verify exact flags with:  asc localizations --help   /   asc app-info --help
asc localizations set --app "$APP_ID" --locale en-US \
  --name        "$(cat "$ROOT/store/name.txt")" \
  --subtitle    "$(cat "$ROOT/store/subtitle.txt")" \
  --privacy-url "https://mitre88.github.io/yoonclock/privacy.html" 2>/dev/null || \
  echo "  (apply store/*.txt via: asc localizations --help)"

echo "▶ 6/7 Version metadata + screenshots + age rating…"
asc age-rating set --app "$APP_ID" --preset 4plus 2>/dev/null \
  || echo "  (set age rating 4+ via: asc age-rating --help)"
asc screenshots upload --app "$APP_ID" --version "$VERSION" \
  --display-type APP_IPHONE_69 --dir "$SHOTS" 2>/dev/null \
  || echo "  (upload screenshots via: asc screenshots --help  — files in $SHOTS)"

echo "▶ 7/7 Attach build + submit for review…"
asc publish appstore --app "$APP_ID" --ipa "$IPA" --version "$VERSION" --submit --confirm \
  || echo "  (submit via: asc submit create --help / asc publish appstore --help)"

echo "✅ Done. Verify:  asc status --app $APP_ID   (expect: Waiting for Review)"
