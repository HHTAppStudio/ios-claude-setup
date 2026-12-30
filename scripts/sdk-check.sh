#!/usr/bin/env bash
# So version SDK private app đang dùng với tag mới nhất trên GitHub.
# Đã gộp vào app → đọc docs/SDK-in-app.md; còn dùng SPM → đọc Package.resolved.
source "$(dirname "$0")/_common.sh"
cd "$ROOT"

DOC="docs/SDK-in-app.md"
SEMVER='[0-9]+\.[0-9]+\.[0-9]+'
RESOLVED="$(git ls-files -co --exclude-standard '*Package.resolved' | head -1)"
PBXPROJ="$(find . -maxdepth 3 -name project.pbxproj -not -path './Pods/*' -not -path './.*' | head -1)"
outdated=0

for kit in AdsKit AnalyticsKit NetworkSDK PurchaseKit; do
  used="" how=""
  if [ -f "$DOC" ]; then
    used=$(grep -E "^\| *$kit *\|" "$DOC" | head -1 | cut -d'|' -f3 | grep -oE "$SEMVER" || true)
    how="gộp trong app"
  fi
  if [ -z "$used" ] && [ -n "$(git ls-files -co --exclude-standard "*Core/SDK/$kit/*" | head -1)" ]; then
    echo "? $kit: đã gộp trong app nhưng $DOC chưa ghi version"
    outdated=1; continue
  fi
  if [ -z "$used" ] && [ -n "$PBXPROJ" ] && grep -qE "relativePath = \"?[^;]*/$kit\"?;" "$PBXPROJ"; then
    echo "? $kit: trỏ tới thư mục trên máy, người khác không build được — đổi sang link GitHub"
    outdated=1; continue
  fi
  if [ -z "$used" ] && [ -n "$RESOLVED" ]; then
    used=$(grep -A6 -E "\"location\" : \".*[/:]$kit(\.git)?\"" "$RESOLVED" | grep '"version"' | head -1 | grep -oE "$SEMVER" || true)
    how="SPM"
  fi
  [ -n "$used" ] || { echo "- $kit: không dùng"; continue; }

  if ! tags=$(git ls-remote --tags --refs "git@github.com:HHTAppStudio/$kit.git" 2>/dev/null); then
    echo "? $kit $used ($how): không đọc được repo — kiểm tra SSH key và quyền vào org HHTAppStudio"
    outdated=1; continue
  fi
  latest=$(echo "$tags" | awk -F/ '{print $NF}' | grep -E "^v?$SEMVER\$" | sed 's/^v//' | sort -V | tail -1)
  if [ "$used" = "$latest" ]; then echo "✓ $kit $used ($how): mới nhất"
  else echo "↑ $kit $used ($how): có bản $latest"; outdated=1; fi
done
exit "$outdated"
