# simple-shelf-scan-android-templates

Claude Code に「Kotlin + Jetpack Compose・端末内で完結する Android アプリ」を **4 フェーズ**で生成させるテンプレートキット。
題材は、書籍のバーコードをスキャンして作る蔵書管理アプリ **ShelfScan**（利用者 1 人・自分の端末に入れて使う）。

[simple-shelf-scan-templates](../simple-shelf-scan-templates)（Rails 8 + MySQL・4 フェーズ）の Android 版。

| | Rails 版 | このキット |
|---|---|---|
| 構成 | Rails（Hotwire）+ MySQL、Puma が HTTPS | Kotlin + Compose（単一モジュール）+ Room。サーバー無し |
| 外部通信 | サーバーから NDL / Google Books | 端末から NDL / Google Books を直接 |
| 認証 | ログイン（1 人） | 無し（端末の画面ロックに任せる） |
| スキャン | ブラウザ + ZXing | CameraX + ML Kit（モデル同梱） |
| 動作確認 | `curl` で実サーバー | 画面なしのエミュレータ（`bin/emulator.sh`） |
| 配布 | 本番 Docker | debug 版を `adb install`（デモ用途） |
| 秘密情報 | `.env.local` → キーチェーン | Gradle がビルド時にキーチェーンを読む |
| フェーズ | 4 | 4 |

## 方針

テンプレートの範囲を変えるときは、次を崩さない。技術の細部は `my-app/docs/` が正。

- 利用者 1 人が自分の端末に入れて使う。ストアには公開しない。
- 端末内で完結する。自前のサーバーは持たず、外部通信は NDL / Google Books を端末から直接呼ぶだけ
  （Rails 版の HTTPS・Docker・ログインを持ち込まないため）。
- 認証は持たない（端末の画面ロックに任せる）。Rails 版からのデータ移行はしない。
- 配布は debug 版の `adb install`（release のビルド設定は作らない）。
- 雛形はビルド基盤（wrapper・`*.gradle.kts`・`libs.versions.toml`・`gradle.properties`）だけ同梱し、`app/` は Phase 1 で生成する。版はキットで固定する。

## 構成

```
.
├── CLAUDE.md                  ← キット開発のルール
├── .claude/settings.json      ← ヘッドレストライアル用の許可リストとフックの登録（ルートで起動したとき）
├── .claude/commands/          ← /simple-shelf-scan-android-templates-trial
├── .claude/hooks/             ← 大きいファイルの全文読みを止める（shunt-lite）・5 時間枠の超過時に待つ（limit-guard）
├── .claude/agents/            ← bulk-reader（止められたファイルの要点を答える読み取り役）
├── bin/
│   ├── run-trial.sh           ← フェーズごとに別セッションでヘッドレス実行
│   ├── reset-phase.sh         ← my-app/ を Phase N の直前に戻す
│   └── init-project.sh        ← 完成した my-app/ を独立したリポジトリとしてコピー
├── prompts/trial-phase.md     ← ヘッドレス実行用プロンプト
├── patches/                   ← ヘッドレス実行からの申し送り（issue-*.md）
└── my-app/                    ← 生成するアプリのルート
    ├── CLAUDE.md              ← プロジェクトのルール（scaffold-only 範囲はコピー時に削除）
    ├── .claude/commands/      ← /verify
    ├── phases/                ← フェーズ 1〜4 の手順書（コピーしない）
    │   ├── phase1-foundation.md ← 雛形・ビルド・エミュレータ
    │   ├── phase2-books.md    ← Room・画面遷移・蔵書の手入力登録・一覧・詳細・削除・bin/ci
    │   ├── phase3-lookup.md   ← 書誌情報の取得
    │   └── phase4-scan.md     ← バーコードスキャン・エミュレータでの確認・README
    ├── docs/
    │   ├── setup.md           ← 前提ツール・版・ビルド設定・API キー・エミュレータ
    │   ├── spec.md            ← パッケージ構成・データ・画面と遷移・テスト
    │   └── features.md        ← 書誌情報の取得・登録・バーコードスキャン
    ├── bin/doctor.sh          ← 環境の検査
    ├── bin/setup-sdk.sh       ← SDK パッケージと AVD の導入（利用者が実行）
    ├── bin/emulator.sh        ← エミュレータの起動・アプリの確認操作（adb は常に -e）
    ├── bin/install-device.sh  ← USB の実機へ debug 版を入れる（利用者が実行）
    ├── bin/ci                 ← ktlint・Android Lint・JVM テスト・debug ビルド
    └── gradlew, gradle/, *.gradle.kts, gradle.properties, .editorconfig ← ビルド基盤（版を固定）
```

## 前提

| ツール | 備考 |
|---|---|
| JDK 21（Temurin） | `my-app/.tool-versions`（mise） |
| Android SDK Command-line Tools | `brew install --cask android-commandlinetools`。`ANDROID_HOME` と PATH の設定は `my-app/docs/setup.md`「前提ツール」 |
| SDK パッケージ・AVD | **ご自身で** `cd my-app && bin/setup-sdk.sh`（ライセンスへの同意を含む） |
| Claude Code | |
| Google Books API キー（任意・推奨） | **ご自身で** キーチェーンに登録する。手順は `my-app/docs/setup.md`「Google Books API キー」 |

`cd my-app && bin/doctor.sh` で検査できます。

## 使い方

### ヘッドレスでトライアルを回す

| フェーズ | 内容 |
|---|---|
| 1 | 雛形・ビルド・エミュレータ |
| 2 | Room・画面遷移・蔵書の手入力登録・一覧・詳細・削除・`bin/ci` |
| 3 | 書誌情報の取得（国立国会図書館サーチ → Google Books） |
| 4 | バーコードスキャン・エミュレータでの確認・README |

```sh
bin/reset-phase.sh 1     # テンプレート状態へ（エミュレータ上のアプリも消す）
bin/run-trial.sh 1 4     # フェーズごとに別セッションで実行（既定モデル: sonnet）
```

成功したフェーズは `~/claude-trial-snapshots/simple-shelf-scan-android/phase<N>/` に保存されます。途中からやり直すときは:

```sh
bin/reset-phase.sh 3     # Phase 2 の完了時点へ戻す
bin/run-trial.sh 3 4
```

`CC_TRIAL_MODEL=opus bin/run-trial.sh 2` のようにモデルを指定できます。判断が要るものは `patches/issue-*.md` に残ります。

リポジトリのルートで起動した Claude Code から、実行と結果の洗い出しまでをまとめて行えます（リセットは先にご自身で）:

```
/simple-shelf-scan-android-templates-trial 1 4
```

### 完成したアプリを独立させる

```sh
bin/init-project.sh ~/works/PrivateProjects/shelf-scan-android
```

## 題材を差し替えるとき

`my-app/docs/spec.md` と `my-app/docs/features.md`、`my-app/CLAUDE.md` の冒頭、Phase 2〜4 の手順書を書き換えます。
`docs/setup.md` と Phase 1 はほぼそのまま使えます（`com.example.shelfscan`・`shelf-scan-*` の名前は置換）。
