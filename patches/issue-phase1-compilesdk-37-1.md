# Compose BOM 2026.11.01 が compileSdk 37.1 を要求し、docs の 37 でビルドが通らない

- フェーズ: 1
- 状態: 未解決
- 決めてほしいこと: compileSdk を 37.1 に上げるか、Compose BOM を compileSdk 37 で通る版に下げるか

## 何が起きたか
`docs/setup.md` どおり `compileSdk = 37` で `./gradlew assembleDebug` を実行すると失敗した。

```
Execution failed for task ':app:checkDebugAarMetadata'
  1.  Dependency 'androidx.compose.animation:animation-android:1.13.0' requires libraries and applications that
      depend on it to compile against version 37.1 or later of the Android APIs.
      :app is currently compiled against android-37.0.
  （foundation-layout-android / foundation-android / ui-tooling-data-android / ui-tooling-android / ui-android も同じ。計 6 件）
```

`gradle/libs.versions.toml` の `composeBom = "2026.11.01"`（Compose 1.13.0）が原因。

このセッションでは、生成物の `app/build.gradle.kts` だけを次のように変えて先へ進んだ（テンプレートは未変更）。

```kotlin
compileSdk {
    version = release(37) {
        minorApiLevel = 1
    }
}
```

これで `ktlintCheck lintDebug assembleDebug` は終了コード 0、エミュレータで「本棚」「蔵書がありません。」を確認、logcat は空。
ただし完了基準の「SDK の版が `docs/setup.md` と一致」は満たしていない（compileSdk が 37.1）。

付随して、Gradle がホストの SDK に次を自動インストールした（ライセンスは承諾済み）。`bin/setup-sdk.sh` の `PACKAGES` と `bin/doctor.sh` はどちらも知らない。
- `build-tools/36.0.0`（AGP 9.5.3 が要求）
- `platforms/android-37.1`（上記の compileSdk 変更で要求）

Phase 2 でもこの `compileSdk`（37.1）のまま、KSP・Room・Coil を足して `bin/ci` が終了コード 0 だった（`app/build.gradle.kts` の該当部分は変えていない）。

Phase 3 でも同じ `compileSdk`（37.1）のまま、OkHttp・kotlinx-serialization-json・`coil-network-okhttp` を足して `bin/ci` が終了コード 0 だった。

Phase 4 でも同じ `compileSdk`（37.1）のまま、CameraX・ML Kit を足して `bin/ci` が終了コード 0 で、API 37.0 のエミュレータで動いた。
生成した `README.md` の版は docs どおり「37」と書いた。

## 選択肢
1. compileSdk を 37.1 に上げる（推奨）。`docs/setup.md` の「バージョン」の表と `app/build.gradle.kts` の表、`bin/setup-sdk.sh` の `PACKAGES`（`platforms;android-37.1`、必要なら `build-tools;36.0.0`）、`bin/doctor.sh` の検査を揃え、AGP 9 の書式（`compileSdk { version = release(37) { minorApiLevel = 1 } }`）を docs に書く。targetSdk・エミュレータのイメージは 37 のまま。
2. Compose BOM を compileSdk 37 で通る版に下げる。`libs.versions.toml` の `composeBom` と、他のライブラリが BOM 経由で連鎖していないかを確かめる。
