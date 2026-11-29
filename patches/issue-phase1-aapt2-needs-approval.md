# ヘッドレス実行で `aapt2 dump badging` が承認待ちになり実行できない

- フェーズ: 1
- 状態: 未解決
- 決めてほしいこと: ヘッドレス実行の「ツールの制約」への追記か、許可の追加か、対応なしか

## 何が起きたか

完了基準「`applicationId`・SDK の版・`debug` の `applicationIdSuffix` が `docs/setup.md` と一致」を APK の実際の値でも確かめようとして、
次のコマンドを打った（手順書・docs が求めているコマンドではない）。

`/opt/homebrew/share/android-commandlinetools/build-tools/37.0.0/aapt2 dump badging app/build/outputs/apk/debug/app-debug.apk`

エラー（原文）: `This command requires approval`

`app/build.gradle.kts` の記述と、`app/build/intermediates/merged_manifests/debug/` のマージ後の manifest を読んで確認し、完了基準は満たせた。
compileSdk は `app/build.gradle.kts` の記述で確認した。

## 選択肢

1. `prompts/trial-phase.md`「ツールの制約」に、`aapt2` は使えず、代わりにマージ後の manifest を `grep -rn` で読むことを足す（推奨。権限を広げずに済む）
2. `.claude/settings.json` で `aapt2 dump` を許可する
3. 対応しない（完了基準は代わりの方法で確かめられる）
