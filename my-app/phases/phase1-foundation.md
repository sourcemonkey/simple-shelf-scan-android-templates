# Phase 1: 雛形・ビルド・エミュレータ

`app/` モジュールを作り、debug ビルドがエミュレータで起動して空の本棚が出るところまで動かす。

> **実行場所**: プロジェクトルート（`settings.gradle.kts` のあるディレクトリ）。`cd` は単独で実行し、直後に `pwd` で確かめる。

## 読む docs

`docs/setup.md`（全体）、`docs/spec.md`（「パッケージ構成」の表と箇条書き、「画面と遷移」の本棚の見出しと 0 件の文言）。

## 前提

テンプレート同梱（作成・確認しない）: `CLAUDE.md`、`docs/`、`phases/`、`.claude/`、`.gitignore`、`.editorconfig`、`.tool-versions`、
`bin/`、`gradlew`、`gradlew.bat`、`gradle/`、`settings.gradle.kts`、`build.gradle.kts`、`gradle.properties`。

## 実行手順

1. `bin/doctor.sh` を実行する。終了コードが 0 でなければ先へ進まず、`[NG]` と対処をユーザーに示す
   （SDK・AVD・キーチェーンの準備は利用者が行う）。
2. `app/build.gradle.kts` を書く（`docs/setup.md`「`app/build.gradle.kts`」の表のうち、署名・API キー以外すべて）。
   依存は表の「基本」「Compose」「状態・遷移」だけを足す（残りは使うフェーズで足す）。`ktlint` プラグインも適用する。
   `app/proguard-rules.pro` は空のファイルで置く。
3. `AndroidManifest.xml`（`ShelfScanApplication`・`MainActivity`、テーマ、`INTERNET` 権限はまだ足さない）、
   `res/values/strings.xml`（`app_name`）・`src/debug/res/values/strings.xml`、テーマ（`ui/theme/`）、ランチャーアイコン。
4. `ShelfScanApplication`（空の `AppContainer` を持つ）、`MainActivity`、`ui/ShelfScanApp`。
   この時点の `ShelfScanApp` は `Scaffold` + `TopAppBar`「本棚」と、中央に「蔵書がありません。」だけを出す（遷移・下部タブは Phase 2）。
5. `./gradlew assembleDebug` → `./gradlew ktlintFormat` → `./gradlew ktlintCheck lintDebug assembleDebug`。終了コード 0 になるまで直す。
6. エミュレータで確かめる: `bin/emulator.sh start` → `bin/emulator.sh install` → `bin/emulator.sh launch` →
   `bin/emulator.sh dump` に「本棚」と「蔵書がありません。」があること。`bin/emulator.sh logcat` が空であること。
   `bin/emulator.sh stop` で止める。

## 完了基準

- [ ] `bin/doctor.sh` が終了コード 0
- [ ] `./gradlew ktlintCheck lintDebug assembleDebug` が終了コード 0
- [ ] `app/build.gradle.kts` の `applicationId`・SDK の版・`debug` の `applicationIdSuffix`・`release` の縮小設定が `docs/setup.md` と一致
- [ ] `org.jetbrains.kotlin.android` を適用していない、版を `app/build.gradle.kts` に直書きしていない（すべて `libs.`）
- [ ] エミュレータで debug 版（`com.example.shelfscan.debug`）が起動し、「本棚」「蔵書がありません。」が出る
- [ ] `git status --short` に `local.properties`・`*.jks`・`build/` が出ていない

## やらないこと

下部タブ・遷移・Room・テスト（Phase 2）、蔵書の画面（Phase 3）、外部 API と API キー（Phase 4）、カメラと署名（Phase 5）。
