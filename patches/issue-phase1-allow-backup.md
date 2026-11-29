# `android:allowBackup` をどうするかが手順書・docs に無い

- フェーズ: 1
- 状態: 未解決
- 決めてほしいこと: 蔵書データを Android の OS バックアップの対象にするか

## 何が起きたか

`phases/phase1-foundation.md` の手順 3 と `docs/setup.md`「`app/build.gradle.kts`」は、`AndroidManifest.xml` の `allowBackup` を指定していない。
今回の生成では属性を書かず、既定値のままにした（既定は `true`）。`./gradlew ktlintCheck lintDebug assembleDebug` は終了コード 0、lint は `No issues found.`。

`phases/phase4-scan.md` の README の項目は「アプリ独自のバックアップ・書き出しは無い。OS のバックアップや機種変更での引き継ぎで復元されるかは保証しない」で、
属性の有無はこの文言からは決まらない。実機でバックアップ・復元されるかは確かめていない。

`CLAUDE.md` は「端末内で完結する」とし、アプリのコードが行う外部への通信を書誌情報と表紙画像の取得に限っている。OS のバックアップをこの扱いに含めるかは書かれていない。

## 選択肢

1. 既定のまま（対象にする）とし、`docs/setup.md` の `AndroidManifest.xml` の段落にそう明記する（推奨。データを失いにくい側で、Phase 4 の README の文言を変えずに済む）
2. `android:allowBackup="false"` を指定すると docs に書き、README の文言も合わせる。端末間の引き継ぎの扱いは、`dataExtractionRules` が要るかを含めて確かめる
