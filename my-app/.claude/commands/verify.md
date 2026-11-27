---
description: 直前の作業が完了基準を満たしているかセルフチェックする
---

カレントはプロジェクトルート（`settings.gradle.kts` のあるディレクトリ）。

1. `app/src/test/` がある場合: `bin/ci` が終了コード 0。無く `app/` がある場合: `./gradlew ktlintCheck lintDebug assembleDebug` が終了コード 0
2. `git status --short -- .` に `local.properties`・`*.jks`・`*.keystore`・`build/`・`.gradle/` が出ていない
3. エミュレータが動いたままなら `bin/emulator.sh stop` で止める
4. 直前に実行した手順書の「完了基準」を Read し、各項目を確かめる。
   手順書が無い作業なら `CLAUDE.md` のルールに沿っているかを確かめる。

報告:

```
✅ <項目> — 根拠: <実行したコマンドと出力の要点>
❌ <項目> — 原因 / 対処案
⚠️ <項目> — コマンドで確かめられなかった理由（docs とコードを読み比べただけの項目はここ）
```

❌ があれば次の作業に進まずに対処する。
