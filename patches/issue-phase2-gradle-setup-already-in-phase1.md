# Phase 1 と Phase 2・3 で、`app/build.gradle.kts` の設定を足すフェーズが食い違う

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: プラグイン・`testOptions`・`room` を Phase 1 で入れるか、使うフェーズ（2・3）で足すか

## 何が起きたか
- `phases/phase1-foundation.md` 手順 2 は「`docs/setup.md`「`app/build.gradle.kts`」の表のうち、API キー以外すべて」。
  表の前の行には `ksp`・`room`・`kotlin.serialization` を含むプラグインがすべて並び、表には `testOptions`・`room` がある。
- `phases/phase2-books.md` 手順 1 は `ksp`・`room` プラグインと `testOptions` を「足す」。
- `phases/phase3-lookup.md` 手順 1 は `kotlin.serialization` プラグインを「足す」。ただし Phase 2 の `ui/Routes.kt`
  （`@Serializable` のルート）がこのプラグインを必要とする。

今回の生成物では、Phase 2 の開始時点で `ksp`・`room`・`kotlin.serialization`・`testOptions`・`room {}` がすべて入っていた。
Phase 2 では依存（DB・テスト・`coil-compose`）だけを足し、`bin/ci` は終了コード 0。

あわせて、開始時点の `app/build.gradle.kts` には、API キーの読み込み（`keychain(...)`）と `buildConfigField` も入っていた。
Phase 1 手順 2 の「API キー以外」と、`phases/phase3-lookup.md` 手順 1 で足すという記述に反する。

Phase 3 の開始時点でも `kotlin.serialization`・API キーの読み込み・`buildConfigField` は入っていた。
手順 1 で足したのは依存 3 つと `INTERNET` 権限だけで、`bin/ci` は終了コード 0。

## 選択肢
1. Phase 1 は使うものだけを入れ、`kotlin.serialization` を足す記述を Phase 3 から Phase 2 手順 1 へ移す。
   Phase 1 手順 2 には入れるプラグインと表の行を列挙する（推奨。依存の「使うフェーズで足す」と揃う）。
2. Phase 1 でプラグインと設定をすべて入れると決め、Phase 2・3 の「足す」からプラグインと `testOptions` を外す。
