# Phase 5: バーコードスキャン・リリースビルド・README

> **実行場所**: プロジェクトルート。

## 読む docs

`docs/features.md`（「バーコードスキャン」）、`docs/setup.md`（「リリース署名鍵」「自分の端末へ入れる」「エミュレータ」）。

## 実行手順

1. 依存の「カメラ・バーコード」を足す。`AndroidManifest.xml` に `CAMERA`・`VIBRATE` と `uses-feature`。
2. スキャンの画面と `ScanViewModel`（Phase 2 の仮の画面を置き換える）。結果カードの「キャンセルする」は Phase 4 で作ってある。
3. テスト（`docs/features.md` のスキャンの「テスト」）。`./gradlew ktlintFormat` → `bin/ci` が終了コード 0。
4. エミュレータで確かめる: `bin/emulator.sh start` → `install` → `launch` → `tap "スキャン"` →
   `dump` に「「カメラを起動」を押してください」→ `bin/emulator.sh grant android.permission.CAMERA` → `tap "カメラを起動"` →
   `dump` に「バーコードを映してください」か「カメラが見つかりません」「カメラを使えません（…）」のどれかが出て、
   `logcat` が空であること（エミュレータの仮想カメラでは読み取りまでは確かめない）→ `tap "停止"` →「停止しました」。
5. リリースビルド: `app/build.gradle.kts` に `signingConfigs.release` と鍵が無いときの失敗（`docs/setup.md`「リリース署名鍵」）、
   `proguard-rules.pro`。次の順で確かめる（本物の鍵・キーチェーンには触れない）:
   - 使い捨ての鍵を作る:
     `keytool -genkeypair -storetype PKCS12 -keystore tmp/trial-release.jks -alias shelf-scan -keyalg RSA -keysize 2048 -validity 1 -dname "CN=trial" -storepass trialpass -keypass trialpass`
   - 存在しない鍵を指して `SHELF_SCAN_KEYSTORE=tmp/none.jks ./gradlew assembleRelease` が「署名鍵がありません」で失敗する
   - `SHELF_SCAN_KEYSTORE=tmp/trial-release.jks SHELF_SCAN_KEYSTORE_PASSWORD=trialpass GOOGLE_BOOKS_API_KEY= ./gradlew assembleRelease` が成功する
   - `bin/emulator.sh install app/build/outputs/apk/release/app-release.apk` → `bin/emulator.sh launch --release` →
     `dump` に「蔵書がありません。」、下部タブを 3 つとも開いて `logcat` が空（R8 で消えたクラスによるクラッシュが無い）
   - `bin/emulator.sh stop`
6. `README.md` を書く: 概要 / 前提ツールと準備（`docs/setup.md`「前提ツール」。SDK・AVD・API キー・署名鍵は利用者が行う）/
   開発の流れ（`bin/doctor.sh` → `bin/ci` → エミュレータでの確認）/ 自分の端末へ入れる / 署名鍵の保管の注意 /
   バックアップが無いこと（アンインストール・機種変更でデータは消える）。値は `docs/setup.md` から写し、docs へのリンクで済む所はリンクにする。

## 完了基準

- [ ] `bin/ci` が終了コード 0
- [ ] 使い捨ての鍵で `assembleRelease` が成功し、エミュレータでリリース版が起動して 3 つのタブでクラッシュしない
- [ ] 鍵が無いと `assembleRelease` が「署名鍵がありません」で失敗する
- [ ] `tmp/trial-release.jks` が追跡対象外（`git check-ignore -v` で確かめる）
- [ ] README に上記の各節がある

## ユーザーが手で確認すること（報告に列挙する）

- 本物の鍵でリリース版を作って実機に入れ（`docs/setup.md`「自分の端末へ入れる」）、スキャンでバーコードを読んで登録まで通ること
- 登録済みの本を読むと「登録済みです」が出ること、価格コード（192…）を読んでも何も起きないこと
- 登録後もカメラを止めずに次の本を読めること、「キャンセルする」で結果が消えて同じ本をすぐ読み直せること
- 読み取り時に振動とビープ音が出ること
