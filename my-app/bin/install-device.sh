#!/usr/bin/env bash
#
# USB でつないだ実機へ debug 版をビルドして入れる（利用者が実行する）。
#   bin/install-device.sh
#
# ビルドの前に USB の実機を確かめ、ちょうど 1 台つながっていなければ [NG] で終了コード 1。
# 上書きできないとき（別の Mac でビルドした版が入っている等）もアンインストールはしない。
set -uo pipefail

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "${APP_DIR}" || exit 1

DEBUG_PKG="com.example.shelfscan.debug"
ACTIVITY="com.example.shelfscan.MainActivity"
DEBUG_APK="app/build/outputs/apk/debug/app-debug.apk"

die() { echo "[NG]   $*" >&2; exit 1; }

if command -v adb >/dev/null 2>&1; then
  ADB="adb"
elif [ -x "${ANDROID_HOME:-}/platform-tools/adb" ]; then
  ADB="${ANDROID_HOME}/platform-tools/adb"
else
  die "adb がありません。ANDROID_HOME を設定し、bin/setup-sdk.sh を実行してください。"
fi

# `adb devices -l` の行のうち、USB 接続（usb: を含む）のものだけを見る
usb_lines="$("${ADB}" devices -l 2>/dev/null | awk 'NR > 1 && / usb:/')"
ready="$(echo "${usb_lines}" | awk '$2 == "device" { print $1 }' | sed '/^$/d')"
count="$(echo "${ready}" | sed '/^$/d' | wc -l | tr -d ' ')"

if [ "${count}" -eq 0 ]; then
  if echo "${usb_lines}" | awk '$2 == "unauthorized"' | grep -q .; then
    die "端末が USB デバッグを許可していません。端末の「USB デバッグを許可しますか？」で「許可」を押してください。"
  fi
  die "USB の実機が見つかりません。ケーブルと、端末の「開発者向けオプション」→「USB デバッグ」を確かめてください。"
fi
if [ "${count}" -gt 1 ]; then
  die "USB の実機が ${count} 台つながっています。1 台だけにしてください: $(echo "${ready}" | paste -sd' ' -)"
fi
serial="${ready}"
model="$("${ADB}" -s "${serial}" shell getprop ro.product.model 2>/dev/null | tr -d '\r')"
echo "[OK]   USB の実機: ${model:-不明}（${serial}）"

./gradlew assembleDebug || die "ビルドに失敗しました。"
[ -f "${DEBUG_APK}" ] || die "APK がありません: ${DEBUG_APK}"

out="$("${ADB}" -s "${serial}" install -r "${DEBUG_APK}" 2>&1)"
status=$?
echo "${out}"
if [ "${status}" -ne 0 ]; then
  if echo "${out}" | grep -q "INSTALL_FAILED_UPDATE_INCOMPATIBLE"; then
    die "署名の違う版（別の Mac でビルドした版など）が入っていて上書きできません。端末でアンインストールしてから再実行してください（データは消えます）。"
  fi
  die "インストールに失敗しました。端末の画面に確認が出ていないか見てください。"
fi

"${ADB}" -s "${serial}" shell am start -n "${DEBUG_PKG}/${ACTIVITY}" >/dev/null 2>&1 || true
echo "[OK]   インストールして起動しました（${DEBUG_PKG}）。"
