#!/usr/bin/env bash
# So version SDK private trong app với tag mới nhất trên GitHub.
# Source trong app → docs/SDK-in-app.md; package trong repo → README cạnh nó; SPM → Package.resolved.
# SDK ngoài 4 kit chung: EXTRA_SDKS="Tên=git-url ..." trong .claude/ios.env.
source "$(dirname "$0")/_common.sh"
cd "$ROOT"

DOC="docs/SDK-in-app.md"
SEMVER='[0-9]+\.[0-9]+\.[0-9]+'
RESOLVED="$(git ls-files -co --exclude-standard '*Package.resolved' | head -1)"
PBXPROJ="$(find . -maxdepth 3 -name project.pbxproj -not -path './Pods/*' -not -path './.*' | head -1)"
outdated=0

for entry in AdsKit AnalyticsKit NetworkSDK PurchaseKit ${EXTRA_SDKS:-}; do
  kit="${entry%%=*}" url="git@github.com:HHTAppStudio/${entry%%=*}.git" used="" how=""
  case "$entry" in *=*) url="${entry#*=}" ;; esac
  if [ -f "$DOC" ]; then
    used=$(grep -E "^\| *$kit *\|" "$DOC" | head -1 | cut -d'|' -f3 | grep -oE "$SEMVER" || true)
    how="trong app"
  fi
  if [ -z "$used" ] && [ -n "$(git ls-files -co --exclude-standard "*Core/SDK/$kit/*" | head -1)" ]; then
    echo "? $kit: đã có trong app nhưng $DOC chưa ghi version"
    outdated=1; continue
  fi
  if [ -z "$used" ] && [ -n "$PBXPROJ" ]; then
    path=$(sed -nE "s@.*relativePath = \"?([^\";]*/$kit)\"?;.*@\1@p" "$PBXPROJ" | head -1)
    case "$path" in
      "") ;;
      /*|../*)
        echo "? $kit: trỏ tới thư mục ngoài repo ($path), người khác không build được — đưa vào app bằng /sdk-vendor"
        outdated=1; continue ;;
      *)
        # Package chép vào repo (vd. LocalPackages/): version ghi ở README cạnh nó.
        used=$(grep -hE "^\| *$kit *\|" "$(dirname "$path")/README.md" 2>/dev/null | head -1 | cut -d'|' -f3 | grep -oE "$SEMVER" || true)
        # Commit đụng tới package sau lúc chép vào = có thể đã khác bản gốc.
        edits=$(($(git log --oneline -- "$path" | wc -l) - 1))
        how="package trong repo"
        [ "$edits" -le 0 ] || how="$how, $edits commit sửa trong app"
        [ -n "$used" ] || { echo "? $kit: package trong repo ($path) nhưng chưa ghi version ở $DOC"; outdated=1; continue; } ;;
    esac
  fi
  if [ -z "$used" ] && [ -n "$RESOLVED" ]; then
    used=$(grep -A6 -E "\"location\" : \".*[/:]$kit(\.git)?\"" "$RESOLVED" | grep '"version"' | head -1 | grep -oE "$SEMVER" || true)
    how="SPM, chưa đưa vào app"
  fi
  [ -n "$used" ] || { echo "- $kit: không dùng"; continue; }

  if ! tags=$(git ls-remote --tags --refs "$url" 2>/dev/null); then
    echo "? $kit $used ($how): không đọc được repo — kiểm tra SSH key và quyền vào $url"
    outdated=1; continue
  fi
  versions=$(echo "$tags" | awk -F/ '{print $NF}' | grep -E "^v?$SEMVER\$" | sed 's/^v//' | sort -V)
  # Major khác có thể không tương thích, nên chỉ báo thêm chứ không tính là bản cập nhật.
  latest=$(echo "$versions" | grep -E "^${used%%.*}\." | tail -1 || true)
  newest=$(echo "$versions" | tail -1)
  note=""
  [ "${newest%%.*}" = "${used%%.*}" ] || note=" (còn dòng $newest, khác major)"
  if [ "$used" = "$latest" ]; then echo "✓ $kit $used ($how): mới nhất$note"
  else echo "↑ $kit $used ($how): có bản ${latest:-?}$note"; outdated=1; fi
done
exit "$outdated"
