# 完了基準「API キーの値がリポジトリ内のファイルに出ていない」の対象と確かめ方が書かれていない

- フェーズ: 3
- 状態: 未解決
- 決めてほしいこと: Git の管理外のビルド生成物（`app/build/`・`.gradle/`）を完了基準の対象に含めるか

## 何が起きたか
`docs/setup.md` のコードでは、`GOOGLE_BOOKS_API_KEY` が未設定のまま Gradle を実行するとキーチェーンの値を読み、
BuildConfig を生成するタスクが走れば `app/build/` の `BuildConfig.java` と APK にキーが入る。
`my-app/CLAUDE.md` の「テストだけ」（`./gradlew testDebugUnitTest`）などはこれに当たるので、
「リポジトリ内のファイル」をディスク上の全ファイルと読むと完了基準を満たせない場合がある。
ソース・テスト・ドキュメントなど書いたファイルと、ログ・報告が対象だと読んだ。

このフェーズで実行した Gradle は `./gradlew ktlintFormat`（環境変数なし。BuildConfig は生成しない）と `bin/ci`（キーは空）。
`ktlintFormat` でも構成の段階でキーは読まれる。構成キャッシュ（`.gradle/`）の中身は確かめていない。

確かめ方も手順に無いので、キーの値を出力しない形にした:
`app/build/generated/source/buildConfig` の値が空であることと、
`grep -rlE 'AIza[0-9A-Za-z_-]{30}'`（ファイル名だけを出す）が `app/src`・`app/build.gradle.kts`・`app/schemas`・
`docs`・`phases`・`bin` で 0 件であることを確かめた。

## 選択肢
1. 完了基準を「API キーの値が、Git で追跡する（追跡し得る）ファイル・ログ・報告に出ていない」にする（推奨）
2. 手順の Gradle をすべて `GOOGLE_BOOKS_API_KEY=""` で実行すると定め、ビルド生成物も対象にする
