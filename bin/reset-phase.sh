#!/usr/bin/env bash
#
# my-app/ を「Phase N を実行する直前」の状態へ戻す。
#   bin/reset-phase.sh 1        テンプレート状態（app/ 未生成）へ
#   bin/reset-phase.sh <N>      Phase N-1 の完了時点（bin/run-trial.sh が保存したスナップショット）へ
#   --yes                       確認を省く
#
# エミュレータ上のアプリ（debug 版・release 版）は常にアンインストールする（実機には触れない）。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="${ROOT}/my-app"
PHASE_MAX=4
SNAPSHOT_DIR="${CC_TRIAL_SNAPSHOT_DIR:-${HOME}/claude-trial-snapshots/simple-shelf-scan-android}"
PACKAGES=(com.example.shelfscan.debug com.example.shelfscan)

PHASE=""
ASSUME_YES=""
for arg in "$@"; do
  case "${arg}" in
    --yes) ASSUME_YES=1 ;;
    *) PHASE="${arg}" ;;
  esac
done
case "${PHASE}" in ''|*[!0-9]*) echo "使い方: bin/reset-phase.sh <1〜${PHASE_MAX}> [--yes]" >&2; exit 1 ;; esac
if [ "${PHASE}" -lt 1 ] || [ "${PHASE}" -gt "${PHASE_MAX}" ]; then
  echo "フェーズ番号は 1〜${PHASE_MAX} です（${PHASE}）。" >&2; exit 1
fi

RESTORE=""
if [ "${PHASE}" -gt 1 ]; then
  RESTORE="${SNAPSHOT_DIR}/phase$((PHASE - 1))"
  if [ ! -f "${RESTORE}/app/build.gradle.kts" ]; then
    echo "Phase $((PHASE - 1)) のスナップショットがありません（${RESTORE}）。bin/reset-phase.sh 1 から実行し直してください。" >&2
    exit 1
  fi
fi

# テンプレートへの未コミットの修正は、掃除で消えるので先に見せる。
changed="$(git -C "${ROOT}" status --porcelain --untracked-files=no -- my-app)"
# app/ 以外の置き場の未追跡ファイルは、テンプレートの新規ファイルとみなす。
untracked="$(git -C "${ROOT}" status --porcelain --untracked-files=all -- \
  my-app/docs my-app/phases my-app/.claude my-app/bin my-app/gradle 'my-app/*.gradle.kts' my-app/gradle.properties \
  | grep '^??' | grep -v -e '/settings\.local\.json$' || true)"
changed="$(printf '%s\n%s' "${changed}" "${untracked}" | sed '/^$/d')"
if [ -n "${changed}" ]; then
  echo "次のテンプレートの変更は未コミットで、リセットすると消えます:"
  printf '%s\n' "${changed}" | sed 's/^/   /'
  if [ -n "${ASSUME_YES}" ]; then
    echo "--yes では未コミットの変更を破棄しません。コミットしてから再実行してください。" >&2
    exit 1
  fi
fi

echo "実行すること:"
echo "   - エミュレータ上の ShelfScan（debug 版・release 版）のアンインストール（データも消えます）"
echo "   - Gradle デーモンの停止、my-app/ の未追跡・除外ファイルの削除と、追跡ファイルの復元"
[ -n "${RESTORE}" ] && echo "   - Phase $((PHASE - 1)) の完了時点のファイルの復元"
echo "   - Phase ${PHASE} 以降のスナップショットの削除"
if [ -z "${ASSUME_YES}" ]; then
  if [ ! -t 0 ]; then
    echo "確認が必要なため端末から実行してください（または --yes）。" >&2
    exit 1
  fi
  printf "続けますか？ [y/N]: "
  read -r answer
  case "${answer}" in [yY]|[yY][eE][sS]) ;; *) echo "取りやめました。"; exit 1 ;; esac
fi

if command -v adb >/dev/null 2>&1 && [ "$(adb -e get-state 2>/dev/null)" = "device" ]; then
  for pkg in "${PACKAGES[@]}"; do
    adb -e uninstall "${pkg}" >/dev/null 2>&1 || true
  done
fi

if [ -x "${APP_DIR}/gradlew" ] && [ -f "${APP_DIR}/gradle/wrapper/gradle-wrapper.jar" ]; then
  (cd "${APP_DIR}" && ./gradlew --stop >/dev/null 2>&1) || true
fi

git -C "${ROOT}" clean -fdxq -e /my-app/.claude/settings.local.json -e /my-app/CLAUDE.local.md -e /my-app/local.properties -- my-app
git -C "${ROOT}" checkout -- my-app

for dir in "${SNAPSHOT_DIR}"/phase*; do
  [ -d "${dir}" ] || continue
  n="${dir##*/phase}"
  if [ "${n}" -ge "${PHASE}" ]; then
    rm -rf "${dir}"
  fi
done

if [ -z "${RESTORE}" ]; then
  echo "✅ my-app/ はテンプレート状態に戻りました。続きは bin/run-trial.sh 1 <終了フェーズ>。"
  exit 0
fi

rsync -a "${RESTORE}/" "${APP_DIR}/"
# スナップショット内のテンプレートは取得時点の版なので、コミット済みの最新に戻す
git -C "${ROOT}" checkout -- my-app
echo "✅ my-app/ は Phase $((PHASE - 1)) の完了時点に戻りました。続きは bin/run-trial.sh ${PHASE} <終了フェーズ>。"
