# セットアップ（依存・ビルド設定・SDK・エミュレータ・秘密情報）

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
| compileSdk / targetSdk / minSdk | 37 / 37 / 26 | `app/build.gradle.kts` |
| build-tools / エミュレータのイメージ | 37.0.0 / `android-37.0;google_apis;arm64-v8a` | `bin/setup-sdk.sh` |
| ライブラリ（Compose BOM・Room・OkHttp・Coil・CameraX・ML Kit など） | — | `gradle/libs.versions.toml` |

テンプレート同梱のビルド基盤（`gradlew`・`gradle/wrapper/`・`gradle/libs.versions.toml`・`settings.gradle.kts`・
ルートの `build.gradle.kts`・`gradle.properties`・`.editorconfig`）は版を変えずに使う。

## `app/build.gradle.kts`

プラグイン: `android.application`、`kotlin.compose`、`kotlin.serialization`、`ksp`、`room`、`ktlint`（すべて `alias(libs.plugins.…)`）。
AGP 9 は Kotlin を内蔵しているので `org.jetbrains.kotlin.android` は**適用しない**。

| 項目 | 値 |
|---|---|
| `namespace` / `applicationId` | `com.example.shelfscan` |
| `compileSdk` / `minSdk` / `targetSdk` | 37 / 26 / 37 |
| `versionCode` / `versionName` | 1 / `"1.0.0"` |
| `buildTypes.debug` | `applicationIdSuffix = ".debug"` |
| `buildTypes.release` | `isMinifyEnabled = true`、`isShrinkResources = true`、`proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")`、署名は「リリース署名鍵」 |
| `buildFeatures` | `compose = true`、`buildConfig = true` |
| Java / Kotlin のターゲット | 17（`compileOptions` の `sourceCompatibility` / `targetCompatibility` と `kotlin { compilerOptions { jvmTarget = JvmTarget.JVM_17 } }`） |
| `testOptions` | `unitTests.isIncludeAndroidResources = true`（Robolectric 用） |
| `lint` | `warningsAsErrors = true`、`abortOnError = true`、`disable += setOf("GradleDependency", "NewerVersionAvailable", "AndroidGradlePluginVersion", "OldTargetApi")`（版はキットで固定しているため） |
| `room` | `schemaDirectory("$projectDir/schemas")`（`app/schemas/` を追跡する） |

アプリ名は `res/values/strings.xml` の `app_name` が「ShelfScan」、`src/debug/res/values/strings.xml` で「ShelfScan (debug)」に上書きする。
ランチャーアイコンは adaptive icon（`mipmap-anydpi-v26/ic_launcher.xml`。前景は本を表すベクター、背景は単色）。

### 依存

| 用途 | ライブラリ（toml の名前） |
|---|---|
| 基本 | `androidx-core-ktx`、`androidx-activity-compose`、`kotlinx-coroutines-android` |
| Compose | `platform(androidx-compose-bom)`、`androidx-compose-ui`、`androidx-compose-material3`、`androidx-compose-material-icons-extended`、`androidx-compose-ui-tooling-preview`（debug に `androidx-compose-ui-tooling`・`androidx-compose-ui-test-manifest`） |
| 状態・遷移 | `androidx-lifecycle-viewmodel-compose`、`androidx-lifecycle-runtime-compose`、`androidx-navigation-compose` |
| DB | `androidx-room-runtime`、`androidx-room-ktx`、`ksp(androidx-room-compiler)` |
| HTTP・JSON | `okhttp`、`kotlinx-serialization-json`（XML は Android 標準の `XmlPullParser`） |
| 画像 | `coil-compose`、`coil-network-okhttp` |
| カメラ・バーコード | `androidx-camera-camera2`、`androidx-camera-lifecycle`、`androidx-camera-view`、`androidx-camera-mlkit-vision`、`mlkit-barcode-scanning` |
| テスト（`testImplementation`） | `junit`、`androidx-test-ext-junit`、`robolectric`、`kotlinx-coroutines-test`、`okhttp-mockwebserver`、`androidx-room-testing`、`platform(androidx-compose-bom)`、`androidx-compose-ui-test-junit4` |

`androidTest`（エミュレータ上の計測テスト）は作らない。テストはすべて `app/src/test/`（JVM・Robolectric）に置く。

## Google Books API キー（任意・推奨）

キー無しの Google Books はほぼ 429 を返し、NDL で見つからない本の書誌と表紙が取れない。キーは APK に入るので、
Google Cloud 側で使い道を絞る。**以下はすべて利用者自身が行う。**

1. Google Cloud コンソールでプロジェクトを作り、「Books API」を有効にする
2. 「認証情報」→「API キーを作成」。キーの制限:
   - アプリケーションの制限:「Android アプリ」。パッケージ名と SHA-1 の組を 2 つ登録する
     （`com.example.shelfscan.debug` + debug 鍵の SHA-1、`com.example.shelfscan` + リリース署名鍵の SHA-1）
   - API の制限: Books API のみ
3. SHA-1 の調べ方:
   ```sh
   keytool -list -v -keystore ~/.android/debug.keystore -storepass android | grep SHA1
   keytool -list -v -keystore ~/.android-keys/shelf-scan-release.jks | grep SHA1
   ```
4. キーを macOS のログインキーチェーンに登録する（`-w` を最後に置くと入力を求められ、シェル履歴に残らない）:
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

Android アプリ制限のキーは、リクエストに `X-Android-Package`（実行中のパッケージ名）と `X-Android-Cert`（署名証明書の
SHA-1。大文字の 16 進・区切りなし）のヘッダーが無いと拒否される。値は実行時に `PackageManager` の署名情報から求める
（`docs/features.md`「書誌情報の取得」）。

## リリース署名鍵

常用のリリース版はこの鍵で署名する。鍵を失くすと上書き更新できず、入れ直し（＝データ消失）になる。
**鍵の作成とパスワードの登録は利用者自身が行い**、鍵ファイルは別の媒体にも保管する。

```sh
mkdir -p ~/.android-keys
keytool -genkeypair -v -storetype PKCS12 -keystore ~/.android-keys/shelf-scan-release.jks \
  -alias shelf-scan -keyalg RSA -keysize 4096 -validity 36500 -dname "CN=ShelfScan"
security add-generic-password -a "$USER" -s shelf-scan-release-keystore -w   # 上で決めたパスワード
```

`app/build.gradle.kts` の `signingConfigs.release`:

| 項目 | 値（環境変数があれば優先） |
|---|---|
| `storeFile` | `SHELF_SCAN_KEYSTORE`、無ければ `~/.android-keys/shelf-scan-release.jks` |
| `storePassword` / `keyPassword` | `SHELF_SCAN_KEYSTORE_PASSWORD`、無ければキーチェーンの `shelf-scan-release-keystore`（PKCS12 なので同じ値） |
| `keyAlias` | `SHELF_SCAN_KEY_ALIAS`、無ければ `shelf-scan` |

- パスワードは鍵ファイルがあるときだけ読む（無いときにキーチェーンを読みに行かない）。
- 鍵ファイルが無いときは `release` に署名設定を付けず、`packageRelease` タスクの `doFirst` で
  「署名鍵がありません: <パス>（docs/setup.md「リリース署名鍵」）」の `GradleException` を投げる。
  debug のビルドと `bin/ci` は鍵が無くても通る。
- `proguard-rules.pro` には kotlinx.serialization の `@Serializable` クラスと、Room・ML Kit が要求するルールだけを書く
  （ライブラリが consumer rules を同梱しているものは書かない）。

### 自分の端末へ入れる（利用者自身が行う）

```sh
./gradlew assembleRelease
adb -d install -r app/build/outputs/apk/release/app-release.apk
```

端末で「開発者向けオプション」→「USB デバッグ」（または「ワイヤレス デバッグ」）を有効にしておく。
debug 版（`.debug`）とリリース版は別アプリとして並べて入れられ、データも別になる。

## エミュレータ

AVD `shelf-scan-api37`（`bin/setup-sdk.sh` が作る）を画面なしで動かす。操作は `bin/emulator.sh` に集約し、adb は常に `-e` に向ける。

```sh
bin/emulator.sh start                 # 起動完了まで待つ（初回は 1〜2 分）
./gradlew assembleDebug
bin/emulator.sh install
bin/emulator.sh launch
bin/emulator.sh dump                  # 画面の文字・要素の位置を確かめる
bin/emulator.sh tap "手入力で登録"     # 文字（または contentDescription）でタップ
bin/emulator.sh type "Test Book"      # ASCII だけ打てる
bin/emulator.sh screenshot tmp/screen.png
bin/emulator.sh logcat                # クラッシュしたとき
bin/emulator.sh stop
```

エミュレータにカメラの実映像は無い。バーコードの読み取りは実機で確かめる。
