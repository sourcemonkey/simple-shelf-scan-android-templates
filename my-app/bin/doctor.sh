#!/usr/bin/env bash
#
# 開発環境の前提条件を検査する（読み取りのみ）。[NG] が 1 つでもあれば終了コード 1。
set -uo pipefail

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "${APP_DIR}" || exit 1

ng=0
ok()   { echo "[OK]   $*"; }
warn() { echo "[WARN] $*"; }
fail() { echo "[NG]   $*"; ng=1; }

# bin/setup-sdk.sh の PACKAGES と揃える
REQUIRED_PACKAGES=("platform-tools" "emulator" "platforms/android-37.0" "build-tools/37.0.0" "system-images/android-37.0/google_apis/arm64-v8a")
AVD_NAME="shelf-scan-api37"

want_java="$(awk '$1 == "java" { print $2 }' .tool-versions 2>/dev/null || true)"
want_major="$(echo "${want_java}" | sed -E 's/^[a-z]+-([0-9]+).*/\1/')"
if ! command -v java >/dev/null 2>&1; then
  fail "java がありません。mise install（.tool-versions: java ${want_java}）を実行してください。"
else
  have="$(java -version 2>&1 | awk -F'"' '/version/ { print $2; exit }')"
  if [ "${have%%.*}" = "${want_major}" ]; then
    ok "java ${have}"
  else
    fail "java ${have:-不明} が使われています（期待: ${want_java}）。mise が他の JDK より先に解決されるか確認してください。"
  fi
fi

if [ -z "${ANDROID_HOME:-}" ]; then
  fail "ANDROID_HOME が設定されていません（docs/setup.md「前提ツール」）。"
elif [ ! -d "${ANDROID_HOME}" ]; then
  fail "ANDROID_HOME のディレクトリがありません: ${ANDROID_HOME}"
else
  ok "ANDROID_HOME=${ANDROID_HOME}"
  for pkg in "${REQUIRED_PACKAGES[@]}"; do
    if [ -d "${ANDROID_HOME}/${pkg}" ]; then
      ok "SDK パッケージ ${pkg}"
    else
      fail "SDK パッケージ ${pkg} がありません。ご自身で bin/setup-sdk.sh を実行してください。"
    fi
  done
fi

for tool in sdkmanager avdmanager adb emulator; do
  if command -v "${tool}" >/dev/null 2>&1; then
    ok "${tool}"
  else
    fail "${tool} が PATH にありません（docs/setup.md「前提ツール」の PATH 設定）。"
  fi
done

if command -v avdmanager >/dev/null 2>&1; then
  if avdmanager list avd -c 2>/dev/null | grep -qx "${AVD_NAME}"; then
    ok "AVD ${AVD_NAME}"
  else
    fail "AVD ${AVD_NAME} がありません。ご自身で bin/setup-sdk.sh を実行してください。"
  fi
fi

if [ -f gradle/wrapper/gradle-wrapper.jar ] && [ -x gradlew ]; then
  ok "Gradle wrapper"
else
  fail "Gradle wrapper（gradlew・gradle/wrapper/gradle-wrapper.jar）がありません。"
fi

if command -v adb >/dev/null 2>&1 && [ "$(adb -d get-state 2>/dev/null)" = "device" ]; then
  warn "実機が USB / Wi-Fi で接続されています（エミュレータでの確認は -e に向くので影響しません）。"
fi

# 値は表示しない（有無だけを見る）
if security find-generic-password -s shelf-scan-google-books >/dev/null 2>&1; then
  ok "キーチェーンに shelf-scan-google-books があります"
else
  warn "キーチェーンに shelf-scan-google-books がありません（任意。無いと Google Books が 429 になりやすい。docs/setup.md「Google Books API キー」）。"
fi

keystore="${SHELF_SCAN_KEYSTORE:-${HOME}/.android-keys/shelf-scan-release.jks}"
if [ -f "${keystore}" ]; then
  ok "リリース署名鍵 ${keystore}"
else
  warn "リリース署名鍵がありません（${keystore}。常用のリリース版を作るときに要る。docs/setup.md「リリース署名鍵」）。"
fi

exit "${ng}"
