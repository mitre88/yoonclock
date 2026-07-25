# Yoonclock — App Store submission runbook

Everything below the one prerequisite is scripted and ready.

## Status

| Step | State |
|------|-------|
| App builds & compiles (Swift 6, iOS 18+) | ✅ done |
| Signed IPA (iPhone Distribution, team 8UTGJ9D5B6) | ✅ `dist/Yoonclock.ipa` |
| App icon + 6 screenshots (1320×2868, no alpha) | ✅ `store/` |
| Bundle ID `com.mitre88.yoonclock` registered | ✅ record `6X9KTCC2R5` |
| App Store provisioning profile | ✅ `Yoonclock App Store` |
| Privacy Policy + Support pages | ✅ GitHub Pages `/docs` |
| **App record created in App Store Connect** | ⛔ **BLOCKED — see below** |
| Build upload → metadata → screenshots → submit | ⏳ scripted, needs the app record |

## The blocker (honest)

A brand-new app **record** cannot be created with an App Store Connect **API key**. This is
an Apple limitation, confirmed directly by the API:

```
POST https://api.appstoreconnect.apple.com/v1/apps  →  HTTP 403
FORBIDDEN_ERROR: The resource 'apps' does not allow 'CREATE'.
Allowed operations are: GET_COLLECTION, GET_INSTANCE, UPDATE
```

`asc apps create` can do it, but only with **Apple ID** authentication (email + password +
2FA) — not the API key. The stored Apple ID credentials (`~/.claude/secrets/asc.env`) are
empty, and this run was instructed not to use a browser for submission. `altool` confirms the
same downstream:

```
ERROR: Cannot determine the Apple ID from Bundle ID 'com.mitre88.yoonclock' and platform 'IOS'. (19)
```

## Step 0 — create the app record (one time, ~30s)

Pick ONE:

**A. `asc` with your Apple ID**
```bash
asc apps create --name "Yoonclock" --bundle-id "com.mitre88.yoonclock" \
  --sku "yoonclock-ios-2026" --primary-locale "en-US" --platform IOS \
  --apple-id "<your-apple-id-email>" --password
# complete 2FA if prompted
```

**B. App Store Connect website** → My Apps → ➕ → New App
- Platform iOS · Name `Yoonclock` · Primary language English (U.S.)
- Bundle ID `com.mitre88.yoonclock` · SKU `yoonclock-ios-2026`

If the name `Yoonclock` is taken, use `Yoonclock Retro Clock` (bundle ID stays the same).

Then grab the app id: `asc apps list | grep -i yoonclock`

## Step 1 — finish everything (scripted)

```bash
./finish-submission.sh <APP_ID>
```

This uploads the build, sets category (Utilities/Lifestyle), price (Free), age rating (4+),
metadata, the six screenshots and the Privacy/Support URLs, attaches the build to version 1.0,
and submits for review. Encryption is already declared exempt in Info.plist
(`ITSAppUsesNonExemptEncryption = NO`).

Verify readiness any time with:
```bash
asc validate --app <APP_ID>
asc status --app <APP_ID>
```
