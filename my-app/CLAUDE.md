# Project: ShelfScan（シェルフスキャン）

書籍のバーコード（ISBN）をカメラで読み取って作る蔵書管理の Android アプリ。
端末内で完結する（自前のサーバー・ログインは無い）。アプリのコードが行う外部への通信は、書誌情報と表紙画像の取得（国立国会図書館サーチ / Google Books）だけ。
ML Kit は、利用状況と診断の情報を自身で Google へ送る。

applicationId / パッケージ: `com.example.shelfscan`（debug 版は `com.example.shelfscan.debug`）

## 構成

Kotlin + Jetpack Compose（Material 3）の単一モジュール（`app/`）。ViewModel + StateFlow、DI は手書きの `AppContainer`。
DB は Room、HTTP は OkHttp、バーコードは CameraX + ML Kit。minSdk 26 / compileSdk 37.1・targetSdk 37。
テストは JVM のテストだけ。画面は画面なしのエミュレータ（`bin/emulator.sh`）で、カメラは実機で利用者が確かめる。

## docs（下表の場面に当たったら、その時点で Read する）

| ファイル | 読む場面 |
|---|---|
| `docs/setup.md` | 依存・版・ビルド設定・SDK・エミュレータ・API キーを扱うとき |
| `docs/spec.md` | パッケージ構成・データ・画面・画面遷移・文言を扱うとき |
| `docs/features.md` | 書誌情報の取得・登録・バーコードスキャンを扱うとき |

<!-- scaffold-only:start -->
## 開発フェーズ（順序厳守）

`phases/phase<N>-*.md` を実行し、終わったら `.claude/commands/verify.md` の手順でセルフチェックする。

1. 雛形・ビルド・エミュレータ
2. Room・画面遷移・蔵書の手入力登録・一覧・詳細・削除・`bin/ci`
3. 書誌情報の取得
4. バーコードスキャン・エミュレータでの確認・README

- 先回りで他フェーズの作業をしない。
- フェーズ実行中はコミットの提案・実行をしない。
<!-- scaffold-only:end -->

## コマンド（カレントはこのディレクトリ）

| 目的 | コマンド |
|---|---|
| 環境の検査 | `bin/doctor.sh` |
| 一括検査（ktlint・Android Lint・JVM テスト・debug ビルド） | `bin/ci` |
| 整形 | `./gradlew ktlintFormat` |
| テストだけ | `./gradlew testDebugUnitTest` |
| エミュレータでの確認 | `bin/emulator.sh start` → `./gradlew assembleDebug` → `bin/emulator.sh install` → `launch` → `dump` → `stop` |

## ルール

- **docs が正**: 実装と docs が食い違ったら docs に従う。曖昧なら推測せず質問する。
- **完了報告の前に `bin/ci` を通す**（終了コード 0。`app/src/test/` が無いうちは `./gradlew ktlintCheck lintDebug assembleDebug`）。
- **端末を壊さない**: adb は `bin/emulator.sh` か `adb -e`（エミュレータ）だけに向ける。実機（`-d`）に対して操作しない（`bin/install-device.sh` は利用者が実行する）。
  `adb uninstall`・`pm clear`・`avdmanager delete`・`sdkmanager --uninstall` は使わない（エミュレータ上のデータ消去は `bin/emulator.sh reset-app`）。
- **秘密情報はコードに書かない**: Google Books の API キーは macOS のキーチェーンにあり、
  ビルド時に Gradle が読む（`docs/setup.md`）。Claude は `security` コマンドでキーチェーンを読まない・書かない。
- **依存の追加は理由を 1 行添える**。`gradle/libs.versions.toml` に無い依存を勝手に足さない。版は toml だけで管理する。
- **Kotlin**: ktlint（`.editorconfig` の設定。`android_studio` スタイル）に従う。ルールを無効にして通さない。ロジックは `domain/`・`data/` に置き、
  Composable と ViewModel を太らせない。外部 HTTP はクライアントクラスに閉じ込め、テストでは MockWebServer に向ける（実際に接続しない）。
- **画面の文言は `res/values/strings.xml`**。`docs/spec.md` の文言をそのまま使う。
- **git**: コミットはユーザーの指示があるときだけ。`git push` しない。`git add .` を使わずファイルを指定する。
  メッセージは Conventional Commits（subject・本文は日本語）。理由は本文の `Why:` に書く。
- **報告**: 「やったこと / 次にやること / 詰まっていること」を簡潔に。
