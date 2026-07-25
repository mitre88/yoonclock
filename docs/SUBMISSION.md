# Butterclock — App Store submission runbook

App Store Connect app: **Butterclock** (app id `6794534416`)
Bundle id `com.mitre88.yoonclock` · SKU `yoonclock-ios-2026` · Team `8UTGJ9D5B6`

> The store name is **Butterclock**. The original "Yoonclock" was rejected by Apple at
> record creation (409 DUPLICATE — the name is already taken on the store). The bundle
> id, SKU, repo slug and Pages URLs still contain `yoonclock`; that is intentional and
> cannot be changed after the record exists. Everything a user sees says Butterclock.

## Build

```bash
xcodegen generate
DEVELOPER_DIR=/Applications/Xcode-26.6-GM.app/Contents/Developer xcodebuild archive \
  -project Yoonclock.xcodeproj -scheme Yoonclock -configuration Release \
  -archivePath build/Yoonclock.xcarchive -destination "generic/platform=iOS" \
  DEVELOPMENT_TEAM=8UTGJ9D5B6
DEVELOPER_DIR=/Applications/Xcode-26.6-GM.app/Contents/Developer xcodebuild -exportArchive \
  -archivePath build/Yoonclock.xcarchive -exportOptionsPlist ExportOptions.plist -exportPath dist/export
xcrun altool --upload-app -f dist/Butterclock.ipa -t ios \
  --apiKey A7X78RHFU7 --apiIssuer b2c45e8e-67ca-43b8-a08c-f3c8efd78f68
```

Screenshots are rendered headlessly (no simulator):
`cd Tools/AssetGen && swift run AssetGen screenshots <dir>` → 6 × 1320×2868, opaque.

## Store state — done via the API key

| Item | State |
|------|-------|
| Build 1 uploaded + processed + attached to 1.0 | done |
| Name / subtitle / privacy policy URL (en-US) | done |
| Description / keywords / promo / support + marketing URL | done |
| Screenshots 6.9" (6 × 1320×2868) | done |
| Primary Utilities · Secondary Lifestyle | done |
| Age rating (all NONE/false → 4+) | done |
| Content rights: does not use third-party content | done |
| Copyright · release AFTER_APPROVAL | done |
| Pricing Free · availability 175 territories | done |
| App Review contact + notes | done |
| Encryption exempt (`ITSAppUsesNonExemptEncryption = false` in Info.plist) | done |

## The one manual step: App Privacy

`POST /v1/appStoreVersions/.../submit` fails with:

```
Associated errors for /v1/appDataUsages/:
  - You must have published answers to your app's data usages.
```

The `appDataUsages` resources are **not exposed on the public App Store Connect API**
(every path 404s with an API key — verified). App Privacy can only be answered with an
Apple ID web session:

- App Store Connect → Butterclock → App Privacy → Get Started
- "Do you or your third-party partners collect data from this app?" → **No**
- Publish

The correct answer for this app is **Data Not Collected** — it has no network code, no
analytics, no SDKs; the only persistence is the user's own face/theme preference in
`UserDefaults`.

Then finish from the CLI:

```bash
asc submit create --app 6794534416 \
  --version-id ce761177-0aa1-482d-a3ef-167de10ea8b9 \
  --build 57e3dac5-2869-4836-af25-ef8a8fa174bb --confirm
asc versions list --app 6794534416   # expect appStoreState WAITING_FOR_REVIEW
```
