# セットアップ（依存・ビルド設定・SDK・エミュレータ・API キー）

カレントはプロジェクトルート（`settings.gradle.kts` のあるディレクトリ）。

## 前提ツール（ホストの Mac。`bin/doctor.sh` が検査する）

| ツール | 入れ方 |
|---|---|
| mise | JDK は `mise install`（`.tool-versions` のとおり） |
| Android SDK Command-line Tools | `brew install --cask android-commandlinetools` |
| SDK パッケージと AVD | `bin/setup-sdk.sh`（ライセンスへの同意を含むので**利用者自身が実行する**） |

シェルの設定（`~/.zshrc` など。**利用者自身が書く**）:

```sh
export ANDROID_HOME="$(brew --prefix)/share/android-commandlinetools"
export PATH="$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:$PATH"
```

`sdkmanager` / `avdmanager` は Homebrew が PATH に置く。`local.properties` は作らない（`ANDROID_HOME` で SDK を見つける）。

## バージョン

| 対象 | バージョン | 一次情報 |
|---|---|---|
| JDK | Temurin 21 | `.tool-versions` |
| Gradle | 9.9.2 | `gradle/wrapper/gradle-wrapper.properties` |
| Android Gradle Plugin | 9.5.3 | `gradle/libs.versions.toml` |
| Kotlin（Compose・serialization のコンパイラプラグイン） | 2.4.21 | 同上 |
| KSP | 2.3.14 | 同上 |
| compileSdk / targetSdk / minSdk | 37.1 / 37 / 26 | `app/build.gradle.kts` |
| platforms / build-tools / エミュレータのイメージ | `android-37.1` / 37.0.0 / `android-37.0;google_apis;arm64-v8a` | `bin/setup-sdk.sh` |
| ライブラリ（Compose BOM・Room・OkHttp・Coil・CameraX・ML Kit など） | — | `gradle/libs.versions.toml` |

テンプレート同梱のビルド基盤（`gradlew`・`gradle/wrapper/`・`gradle/libs.versions.toml`・`settings.gradle.kts`・
ルートの `build.gradle.kts`・`gradle.properties`・`.editorconfig`）は版を変えずに使う。

## `app/build.gradle.kts`

プラグイン: `android.application`、`kotlin.compose`、`kotlin.serialization`、`ksp`、`room`、`ktlint`（すべて `alias(libs.plugins.…)`）。
AGP 9 は Kotlin を内蔵しているので `org.jetbrains.kotlin.android` は**適用しない**。

| 項目 | 値 |
|---|---|
| `namespace` / `applicationId` | `com.example.shelfscan` |
| `compileSdk` / `minSdk` / `targetSdk` | 37.1（`compileSdk { version = release(37) { minorApiLevel = 1 } }`。Compose BOM が 37.1 を要求する）/ 26 / 37 |
| `versionCode` / `versionName` | 1 / `"1.0.0"` |
| `buildTypes.debug` | `applicationIdSuffix = ".debug"`（`release` は設定しない。使うのは debug 版だけ） |
| `buildFeatures` | `compose = true`、`buildConfig = true` |
| Java / Kotlin のターゲット | 17（`compileOptions` の `sourceCompatibility` / `targetCompatibility` と `kotlin { compilerOptions { jvmTarget = JvmTarget.JVM_17 } }`） |
| `testOptions` | `unitTests.isReturnDefaultValues = true`（JVM のテストで `android.util.Log` などを呼んでも落ちないように） |
| `room` | `schemaDirectory("$projectDir/schemas")`（`app/schemas/` を追跡する） |
| `ktlint` | `version = libs.versions.ktlint.get()`（ktlint 本体の版を toml に合わせる） |
| `lint` | `disable += setOf("AndroidGradlePluginVersion", "GradleDependency")`（新しい版の案内は出さない。版は「バージョン」の表でまとめて上げる） |

アプリ名は `res/values/strings.xml` の `app_name` が「ShelfScan」、`src/debug/res/values/strings.xml` で「ShelfScan (debug)」に上書きする。
ランチャーアイコンは adaptive icon（`mipmap-anydpi/ic_launcher.xml`。前景は本を表すベクター、背景は単色）。

`AndroidManifest.xml` の `application` のテーマは `@style/Theme.ShelfScan`（`res/values/themes.xml` の親は `android:Theme.Material.Light.NoActionBar`、
`res/values-night/themes.xml` は `android:Theme.Material.NoActionBar`）。`MainActivity` は `android:windowSoftInputMode="adjustResize"`。
`android:allowBackup` は書かない（既定の `true` のまま。OS のバックアップの対象にする）。

### 依存

| 用途 | ライブラリ（toml の名前） |
|---|---|
| 基本 | `androidx-core-ktx`、`androidx-activity-compose`、`kotlinx-coroutines-android` |
| Compose | `platform(androidx-compose-bom)`、`androidx-compose-ui`、`androidx-compose-material3`、`androidx-compose-material-icons-extended`、`androidx-compose-ui-tooling-preview`（debug に `androidx-compose-ui-tooling`） |
| 状態・遷移 | `androidx-lifecycle-viewmodel-compose`、`androidx-lifecycle-runtime-compose`、`androidx-navigation-compose` |
| DB | `androidx-room-runtime`、`androidx-room-ktx`、`ksp(androidx-room-compiler)` |
| HTTP・JSON | `okhttp`、`kotlinx-serialization-json`（XML は Android 標準の `javax.xml.parsers.DocumentBuilderFactory`） |
| 画像 | `coil-compose`、`coil-network-okhttp` |
| カメラ・バーコード | `androidx-camera-camera2`、`androidx-camera-lifecycle`、`androidx-camera-view`、`androidx-camera-mlkit-vision`、`mlkit-barcode-scanning` |
| テスト（`testImplementation`） | `junit`、`kotlinx-coroutines-test`、`okhttp-mockwebserver` |

テストは `app/src/test/` の JVM のテストだけ（Robolectric・`androidTest`・画面のテストは作らない）。

## Google Books API キー（任意・推奨）

キー無しの Google Books はほぼ 429 を返し、NDL で見つからない本の書誌と表紙が取れない。キーは APK に入る。**以下はすべて利用者自身が行う。**

1. Google Cloud コンソールでプロジェクトを作り、「Books API」を有効にする
2. 「認証情報」→「API キーを作成」。キーの制限は「API の制限: Books API のみ」（アプリケーションの制限は付けない）
3. キーを macOS のログインキーチェーンに登録する（`-w` を最後に置くと入力を求められ、シェル履歴に残らない）:
   ```sh
   security add-generic-password -a "$USER" -s shelf-scan-google-books -w
   ```

`app/build.gradle.kts` はビルド時に、環境変数 `GOOGLE_BOOKS_API_KEY`（あれば優先。`bin/ci` は空にする）か
キーチェーンの `shelf-scan-google-books` を読み、`BuildConfig.GOOGLE_BOOKS_API_KEY` に入れる。どちらも無ければ空文字でビルドは通る。

```kotlin
fun keychain(service: String): Provider<String> =
    providers.exec {
        commandLine("security", "find-generic-password", "-s", service, "-w")
        isIgnoreExitValue = true
    }.standardOutput.asText.map { it.trim() }

val googleBooksApiKey: String =
    providers.environmentVariable("GOOGLE_BOOKS_API_KEY")
        .orElse(keychain("shelf-scan-google-books"))
        .getOrElse("")
// defaultConfig { buildConfigField("String", "GOOGLE_BOOKS_API_KEY", "\"$googleBooksApiKey\"") }
```

## 自分の端末へ入れる（利用者自身が行う）

端末で「開発者向けオプション」→「USB デバッグ」を有効にして USB で接続し:

```sh
bin/install-device.sh
```

USB の実機がちょうど 1 台つながっているかを先に確かめ（違えば `[NG]` で終了）、`assembleDebug` → `adb install -r` → 起動まで行う。

debug 鍵（`~/.android/debug.keystore`）は別の Mac では異なるので、別の Mac でビルドした版は上書きできない（入れ直し＝データ消失）。

## エミュレータ

AVD `shelf-scan-api37`（`bin/setup-sdk.sh` が作る）を画面なしで動かす。操作は `bin/emulator.sh` に集約し、adb は常に `-e` に向ける。

```sh
bin/emulator.sh start                 # 起動完了まで待つ（初回は 1〜2 分）
./gradlew assembleDebug
bin/emulator.sh install
bin/emulator.sh launch
bin/emulator.sh dump                  # 画面の文字・要素の位置を確かめる
bin/emulator.sh tap "手入力で登録"     # 文字（または contentDescription）でタップ
bin/emulator.sh wait 30 "停止しました"  # どれかの文字が出るまで待つ（秒数の上限つき）
bin/emulator.sh type "Test Book"      # ASCII だけ打てる
bin/emulator.sh hide-keyboard         # キーボードが出ていれば閉じる
bin/emulator.sh screenshot tmp/screen.png
bin/emulator.sh logcat                # クラッシュしたとき
bin/emulator.sh stop
```

エミュレータにカメラの実映像は無い。バーコードの読み取りは実機で確かめる。
