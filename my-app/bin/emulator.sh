#!/usr/bin/env bash
#
# エミュレータ（画面なし）の起動と、アプリの確認操作。adb は常に -e（エミュレータ）に向け、実機には触れない。
#
#   bin/emulator.sh start                  AVD を画面なしで起動し、起動完了まで待つ（アニメーションを切る）
#   bin/emulator.sh stop                   エミュレータを止める
#   bin/emulator.sh install [<apk>]        APK を入れる（既定: debug の APK）
#   bin/emulator.sh launch                 アプリ（debug 版）を起動する
#   bin/emulator.sh dump                   今の画面の要素を 1 行ずつ出す（text / desc / clickable / bounds）
#   bin/emulator.sh tap <文字列>            text か content-desc が一致する要素の中心をタップする
#   bin/emulator.sh wait <秒> <文字列>...    どれかの文字列を含む要素が出るまで 1 秒ごとに dump する（出なければ終了コード 1）
#   bin/emulator.sh type <ASCII 文字列>     フォーカス中の入力欄に打つ（日本語は打てない）
#   bin/emulator.sh key <KEYCODE>          キーを送る（例: KEYCODE_BACK、KEYCODE_ENTER）
#   bin/emulator.sh hide-keyboard          キーボードが出ていれば閉じる（出ていなければ何もしない）
#   bin/emulator.sh grant <権限>            debug 版に実行時の権限を与える（例: android.permission.CAMERA）
#   bin/emulator.sh reset-app              アプリのデータを消す（エミュレータ上のみ）
#   bin/emulator.sh screenshot <png>       スクリーンショットを保存する（tmp/ の下を使う）
#   bin/emulator.sh logcat                 クラッシュと AndroidRuntime のログを出す
set -uo pipefail

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "${APP_DIR}" || exit 1

AVD_NAME="shelf-scan-api37"
DEBUG_PKG="com.example.shelfscan.debug"
ACTIVITY="com.example.shelfscan.MainActivity"
DEBUG_APK="app/build/outputs/apk/debug/app-debug.apk"
BOOT_TIMEOUT=240

ADB=(adb -e)

die() { echo "$*" >&2; exit 1; }

running() { [ "$("${ADB[@]}" get-state 2>/dev/null)" = "device" ]; }

require_running() { running || die "エミュレータが動いていません。bin/emulator.sh start を先に実行してください。"; }

# uiautomator の XML を 1 要素 1 行に直す
dump_nodes() {
  "${ADB[@]}" shell uiautomator dump /sdcard/window.xml >/dev/null 2>&1 || die "画面を取得できませんでした。"
  "${ADB[@]}" exec-out cat /sdcard/window.xml | awk 'BEGIN { RS = "<node " } NR > 1 {
    text = ""; desc = ""; click = ""; bounds = ""
    if (match($0, / text="[^"]*"/)) text = substr($0, RSTART + 7, RLENGTH - 8)
    if (match($0, /content-desc="[^"]*"/)) desc = substr($0, RSTART + 14, RLENGTH - 15)
    if (match($0, /clickable="[^"]*"/)) click = substr($0, RSTART + 11, RLENGTH - 12)
    if (match($0, /bounds="[^"]*"/)) bounds = substr($0, RSTART + 8, RLENGTH - 9)
    if (text != "" || desc != "") printf "text=%s | desc=%s | clickable=%s | bounds=%s\n", text, desc, click, bounds
  }'
}

cmd="${1:-}"
[ -n "${cmd}" ] || { sed -n '3,18p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }
shift

case "${cmd}" in
  start)
    if running; then echo "エミュレータは起動済みです。"; exit 0; fi
    command -v emulator >/dev/null 2>&1 || die "emulator がありません。bin/setup-sdk.sh を実行してください。"
    mkdir -p tmp
    nohup emulator -avd "${AVD_NAME}" -no-window -no-audio -no-boot-anim -no-snapshot-save -gpu swiftshader_indirect \
      >tmp/emulator.log 2>&1 &
    "${ADB[@]}" wait-for-device
    waited=0
    until [ "$("${ADB[@]}" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; do
      sleep 2; waited=$((waited + 2))
      [ "${waited}" -lt "${BOOT_TIMEOUT}" ] || die "起動が ${BOOT_TIMEOUT} 秒で終わりませんでした（tmp/emulator.log）。"
    done
    for s in window_animation_scale transition_animation_scale animator_duration_scale; do
      "${ADB[@]}" shell settings put global "${s}" 0
    done
    echo "エミュレータが起動しました（${AVD_NAME}）。"
    ;;
  stop)
    if running; then "${ADB[@]}" emu kill >/dev/null; echo "エミュレータを止めました。"; else echo "エミュレータは動いていません。"; fi
    ;;
  install)
    require_running
    apk="${1:-${DEBUG_APK}}"
    [ -f "${apk}" ] || die "APK がありません: ${apk}（先に ./gradlew assembleDebug）"
    "${ADB[@]}" install -r "${apk}"
    ;;
  launch)
    require_running
    pkg="${DEBUG_PKG}"
    "${ADB[@]}" shell am start -W -n "${pkg}/${ACTIVITY}"
    ;;
  dump)
    require_running
    dump_nodes
    ;;
  tap)
    require_running
    target="${1:?タップする文字列を指定してください}"
    line="$(dump_nodes | awk -F' [|] ' -v t="${target}" '$1 == "text=" t || $2 == "desc=" t { print; exit }')"
    [ -n "${line}" ] || die "「${target}」が画面にありません（bin/emulator.sh dump で確かめる）。"
    read -r x1 y1 x2 y2 <<<"$(echo "${line}" | sed -E 's/.*bounds=\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\].*/\1 \2 \3 \4/')"
    "${ADB[@]}" shell input tap $(((x1 + x2) / 2)) $(((y1 + y2) / 2))
    echo "タップしました: ${target}"
    ;;
  wait)
    require_running
    limit="${1:?待つ秒数を指定してください}"
    shift
    [ "$#" -gt 0 ] || die "待つ文字列を指定してください。"
    start_at=${SECONDS}
    while :; do
      nodes="$(dump_nodes)"
      for t in "$@"; do
        line="$(printf '%s\n' "${nodes}" | awk -F' [|] ' -v t="${t}" 'index($1, t) || index($2, t) { print; exit }')"
        if [ -n "${line}" ]; then
          echo "出ました（$((SECONDS - start_at)) 秒）: ${line}"
          exit 0
        fi
      done
      [ $((SECONDS - start_at)) -lt "${limit}" ] || die "${limit} 秒たっても出ませんでした: $*"
      sleep 1
    done
    ;;
  type)
    require_running
    text="${1:?入力する文字列を指定してください}"
    LC_ALL=C; case "${text}" in *[![:print:]]*) die "ASCII の文字列だけを入力できます。" ;; esac
    "${ADB[@]}" shell input text "${text// /%s}"
    ;;
  key)
    require_running
    "${ADB[@]}" shell input keyevent "${1:?KEYCODE を指定してください}"
    ;;
  hide-keyboard)
    require_running
    if "${ADB[@]}" shell dumpsys input_method | grep -q 'mInputShown=true'; then
      "${ADB[@]}" shell input keyevent KEYCODE_BACK
      echo "キーボードを閉じました。"
    else
      echo "キーボードは出ていません。"
    fi
    ;;
  grant)
    require_running
    "${ADB[@]}" shell pm grant "${DEBUG_PKG}" "${1:?権限を指定してください}"
    ;;
  reset-app)
    require_running
    "${ADB[@]}" shell pm clear "${DEBUG_PKG}"
    ;;
  screenshot)
    require_running
    out="${1:?保存先を指定してください（例: tmp/screen.png）}"
    mkdir -p "$(dirname "${out}")"
    "${ADB[@]}" exec-out screencap -p >"${out}"
    echo "保存しました: ${out}"
    ;;
  logcat)
    require_running
    "${ADB[@]}" logcat -d -b crash
    "${ADB[@]}" logcat -d -s AndroidRuntime:E
    ;;
  *)
    die "不明なサブコマンド: ${cmd}"
    ;;
esac
