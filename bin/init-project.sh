#!/usr/bin/env bash
#
# 完成した my-app/ を独立したリポジトリとしてコピーし、git を初期化する。
#   bin/init-project.sh <コピー先>     例: bin/init-project.sh ~/works/PrivateProjects/shelf-scan-android
#
# phases/ と、CLAUDE.md の scaffold-only マーカー内は持ち込まない。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="${ROOT}/my-app"

if [ "$#" -ne 1 ]; then
  echo "使い方: bin/init-project.sh <コピー先>" >&2; exit 1
fi
DEST="$1"
if [ ! -f "${APP_DIR}/app/build.gradle.kts" ]; then
  echo "my-app/ にアプリがまだ生成されていません。" >&2; exit 1
fi
if [ -e "${DEST}" ] && [ -n "$(ls -A "${DEST}" 2>/dev/null)" ]; then
  echo "コピー先が空ではありません: ${DEST}" >&2; exit 1
fi

mkdir -p "${DEST}"
DEST="$(cd "${DEST}" && pwd)"

rsync -a \
  --exclude '/phases/' \
  --exclude '/.claude/commands/phase.md' \
  --exclude '/.claude/settings.local.json' \
  --exclude '/CLAUDE.local.md' \
  --exclude '/.gradle/' --exclude '/.kotlin/' --exclude '/build/' --exclude '/app/build/' \
  --exclude '/tmp/*' --exclude '/local.properties' \
  --exclude '*.jks' --exclude '*.keystore' --exclude '*.p12' --exclude 'keystore.properties' \
  "${APP_DIR}/" "${DEST}/"

# scaffold-only マーカー内を削除
awk '/<!-- scaffold-only:start -->/ { skip = 1; next } /<!-- scaffold-only:end -->/ { skip = 0; next } !skip' \
  "${DEST}/CLAUDE.md" > "${DEST}/CLAUDE.md.tmp" && mv "${DEST}/CLAUDE.md.tmp" "${DEST}/CLAUDE.md"

mkdir -p "${DEST}/tmp" && touch "${DEST}/tmp/.keep"
git -C "${DEST}" init -q -b main

echo "✅ ${DEST} にコピーしました。"
echo "   次: cd ${DEST} && bin/doctor.sh && bin/ci"
if grep -rn "phases/\|/phase \|scaffold\|Phase [0-9]" "${DEST}/CLAUDE.md" "${DEST}/docs" "${DEST}/.claude" "${DEST}/bin" 2>/dev/null; then
  echo "⚠ 上の行にキット由来の記述が残っています。" >&2
fi
