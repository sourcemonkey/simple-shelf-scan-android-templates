#!/usr/bin/env bash
# limit-guard.sh — PreToolUseフック:
# 5時間制限が閾値超過ならリセットまで待機してから続行
#
# 待機は一発の sleep ではなく「短い間隔で使用率を再取得しながら待つ」形にする。
# リセット境界の直後は API が「新しい resets_at」と「更新前の utilization」を
# 混ぜて返すことがあり、一発 sleep だとその誤検知を掴んだまま次の枠まで
# 丸 5 時間眠ってしまうため（待機明け → 誤検知 → 再度 5 時間待機、が続く）。
set -uo pipefail

# ユーザー単位のコピーは、プロジェクトが同じフックを持っていれば譲る（二重に待たない）。
HOOK_DIR="$(cd "$(dirname "$0")" && pwd -P)"
if [[ -n "${CLAUDE_PROJECT_DIR:-}" && -f "$CLAUDE_PROJECT_DIR/.claude/hooks/limit-guard.sh" ]]; then
  [[ "$(cd "$CLAUDE_PROJECT_DIR/.claude/hooks" && pwd -P)" == "$HOOK_DIR" ]] || exit 0
fi

# 対話セッションでは待機しない。
# 本フックはユーザーレベルの settings.json に matcher "*" で登録されており、
# 無指定だとこのマシンの全セッションのツール呼び出しをブロックする。人が
# 見ている場面では、5 時間枠の回復を待つかどうかは本人が決めればよく、
# 無出力のまま最大 5.4 時間止まる方が害が大きい（フックは完走するまで
# transcript に何も残さないため、原因も追えない）。
# 値は CLAUDE_CODE_ENTRYPOINT: sdk-cli=ヘッドレス / claude-desktop=アプリ /
# cli=ターミナルの対話。未設定・未知の値は「待機する」側に倒す（ヘッドレスの
# 保護が黙って消えるより、余計に待つ方が気づける）。
SKIP_ENTRYPOINTS="${CC_GUARD_SKIP_ENTRYPOINTS:-claude-desktop cli}"
for ep in $SKIP_ENTRYPOINTS; do
  [[ "${CLAUDE_CODE_ENTRYPOINT:-}" == "$ep" ]] && exit 0
done

THRESHOLD="${CC_GUARD_THRESHOLD:-90}"
BUFFER="${CC_GUARD_BUFFER:-120}"        # リセット後の余裕(秒)
INTERVAL="${CC_GUARD_INTERVAL:-120}"    # 使用率の再確認間隔(秒)
# 保険の上限。settings.json のフック timeout(19800秒) より短くして、
# Claude Code 側に強制終了される前に自力で抜けられるようにする
MAX_WAIT="${CC_GUARD_MAX_WAIT:-19500}"
CACHE="$HOME/.claude/cc-guard-usage.txt"

read_usage() {
  if [[ -n "${CC_GUARD_FAKE:-}" ]]; then
    # テスト用: CC_GUARD_FAKE="96 <epoch>" で使用率とリセット時刻を偽装
    echo "$CC_GUARD_FAKE"
  else
    bash "$HOOK_DIR/check_usage.sh" 2>/dev/null || echo '0 0'
  fi
}

read -r pct reset_epoch <<< "$(read_usage)"
pct=${pct:-0}; reset_epoch=${reset_epoch:-0}

# 閾値以下なら何もしない（大半のケースはここで抜ける）
(( pct > THRESHOLD )) || exit 0

start=$(date +%s)
reset_hm=$(date -r "$reset_epoch" '+%H:%M' 2>/dev/null || date -d "@$reset_epoch" '+%H:%M')
echo "⏸ 5時間制限 ${pct}% 到達。${reset_hm} のリセットまで待機します(${INTERVAL}秒ごとに再確認)" >&2

while :; do
  now=$(date +%s)
  if (( now - start >= MAX_WAIT )); then
    echo "▶ 最大待機時間に到達したため作業を再開します(使用率 ${pct}%)" >&2
    break
  fi

  # 次の再確認までの待ち。リセット時刻+BUFFER までは長めに寝てよいが、
  # 一度に眠るのは INTERVAL まで（誤検知から早く復帰するため）
  target=$(( reset_epoch + BUFFER ))
  nap=$INTERVAL
  if (( now < target )); then
    remain=$(( target - now ))
    (( remain < nap )) && nap=$remain
  fi
  (( nap < 1 )) && nap=1
  sleep "$nap"

  rm -f "$CACHE"   # キャッシュを破棄して必ず取り直す
  read -r pct reset_epoch <<< "$(read_usage)"
  pct=${pct:-0}; reset_epoch=${reset_epoch:-0}

  if (( pct <= THRESHOLD )); then
    echo "▶ 使用率 ${pct}% に低下。作業を再開します" >&2
    break
  fi
done

exit 0
