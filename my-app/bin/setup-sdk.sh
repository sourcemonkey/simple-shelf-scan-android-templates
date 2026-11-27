#!/usr/bin/env bash
#
# Android SDK の固定パッケージを入れ、エミュレータ用の AVD を作る。**利用者自身が実行する**（ライセンスへの同意を含む）。
#   前提: brew install --cask android-commandlinetools、ANDROID_HOME の設定（docs/setup.md「前提ツール」）
# 版を上げるときは PACKAGES と docs/setup.md「バージョン」の表を揃える。
set -euo pipefail

: "${ANDROID_HOME:?ANDROID_HOME を設定してください（docs/setup.md「前提ツール」）}"

PACKAGES=(
  "platform-tools"
  "emulator"
  "platforms;android-37.0"
  "build-tools;37.0.0"
  "system-images;android-37.0;google_apis;arm64-v8a"
)
AVD_NAME="shelf-scan-api37"
AVD_IMAGE="system-images;android-37.0;google_apis;arm64-v8a"

if ! command -v sdkmanager >/dev/null 2>&1; then
  echo "sdkmanager がありません。brew install --cask android-commandlinetools を実行してください。" >&2
  exit 1
fi

echo "Android SDK のライセンスを確認します（内容を読んで同意してください）。"
sdkmanager --sdk_root="${ANDROID_HOME}" --licenses

sdkmanager --sdk_root="${ANDROID_HOME}" --install "${PACKAGES[@]}"

if avdmanager list avd -c 2>/dev/null | grep -qx "${AVD_NAME}"; then
  echo "AVD ${AVD_NAME} は作成済みです。"
else
  echo "no" | avdmanager create avd --name "${AVD_NAME}" --package "${AVD_IMAGE}" --device "pixel_8"
fi

echo "✅ SDK と AVD（${AVD_NAME}）を用意しました。bin/doctor.sh で確かめてください。"
