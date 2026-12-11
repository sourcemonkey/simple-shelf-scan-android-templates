# simple-shelf-scan-android-templates

Android アプリ（Kotlin + Jetpack Compose・端末内で完結）を Claude Code に 4 フェーズで生成させるテンプレートキット。
`my-app/` は検証用のサンプル（題材: 蔵書管理アプリ ShelfScan）で、生成 → 検証 → `bin/reset-phase.sh` で破棄、を繰り返す。

- **成果物**: `my-app/CLAUDE.md`・`my-app/docs/`・`my-app/phases/`・`my-app/.claude/`・`my-app/bin/`・
  `my-app/gradle/`・`my-app/*.gradle.kts`・`my-app/gradle.properties`・`my-app/gradlew*`・`bin/`・`prompts/`・`mods/`。
  実際にフェーズを走らせて再現するかが唯一の判断基準。
- **`my-app/` のフェーズ生成物（`my-app/app/` など）はコミットしない。**
- 稼働先はローカルの Mac とエミュレータ、利用者の Android 端末。ストア公開の懸念は論点にしない。
- テンプレートの範囲を変える判断は `README.md`「方針」に従う。

## フックとエージェント

`.claude/hooks/` と `.claude/agents/bulk-reader.md` は対話セッションとトライアルの子セッションの両方に効く。
`~/.claude/` に同名のフックがあっても、このリポジトリではこちらだけが動く。中身を変えたら `~/.claude/` 側にも同じ変更を入れる。

`mods/trial-guard/` は `bin/run-trial.sh` が `--plugin-dir` で子セッションにだけ読み込む mod。変えたら `claude plugin validate mods/trial-guard` と `claude plugin test mods/trial-guard` を通す。

## patches/

ヘッドレス実行（`prompts/trial-phase.md`）が判断を仰ぐ事項を `patches/issue-phase<N>-<slug>.md` に残す。
**対話セッションの開始時に `patches/issue-*.md` があれば、最初の依頼に取り掛かる前に件名を一覧で提示する**
（ヘッドレス実行では提示しない）。解決したら対話セッションで削除する。

## git（このリポジトリ自身）

- `main` に直接コミットしてよい。対話セッションではコミットにユーザーの指示が要る。
  ヘッドレス実行はプロンプトで起動されたこと自体を指示とみなす。
- `git push` しない。`git add .` を使わずファイルを指定し、コミット前に `git status` で混入を確認する。
- Conventional Commits（subject・本文は日本語）。理由・経緯は本文の `Why:` に書く。

## 指示ファイルの書き方

`CLAUDE.md` / `docs/` / `phases/` / `.claude/` / `prompts/` は読まれるたびにトークンを使う。
「何をするか」だけを書き、経緯・日付・観測したエラーはコミットメッセージへ。
注記は「これが無いと実行結果が変わるか」に答えられるものだけ残す。

`my-app/` 配下は `bin/init-project.sh` で利用者のリポジトリへコピーされる（`phases/` と `scaffold-only` マーカー内は除く）。
`prompts/`・`patches/`・トライアルへの言及を書かない。

## バージョンを上げるとき

`my-app/gradle/libs.versions.toml`・`my-app/gradle/wrapper/gradle-wrapper.properties`・`my-app/.tool-versions`・
`my-app/bin/setup-sdk.sh` の `PACKAGES`・`my-app/bin/doctor.sh` の `REQUIRED_PACKAGES`・`my-app/docs/setup.md`「バージョン」の表を揃えて変え、Phase 1〜4 を通して確かめる。
