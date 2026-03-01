# TestFlight Submission Checklist — Ranch Legends

## Pre-Build

- [ ] **Bundle Identifier**: `com.ranchlegends.app` (verify in Xcode > Target > General)
- [ ] **Version Number**: `1.0.0` (CFBundleShortVersionString)
- [ ] **Build Number**: Incremented from last upload (CFBundleVersion)
- [ ] **Deployment Target**: iOS 16.0
- [ ] **Supported Devices**: iPhone (primary), iPad (compatible)
- [ ] **Supported Orientations**: Portrait only (iPhone), Portrait + Landscape (iPad)

## Signing & Certificates

- [ ] **Apple Developer Account**: Active membership
- [ ] **Signing Certificate**: iOS Distribution certificate valid and not expired
- [ ] **Provisioning Profile**: App Store distribution profile includes correct Bundle ID
- [ ] **Automatic Signing**: If using, verify Team selected in Xcode
- [ ] **Capabilities**: No special capabilities required (no Push via APNs server, local notifications only via UNUserNotificationCenter)

## Google Mobile Ads SDK

- [ ] **SDK Installation**: Via SPM (`https://github.com/googleads/swift-package-manager-google-mobile-ads.git`) or CocoaPods (`pod 'Google-Mobile-Ads-SDK'`)
- [ ] **Info.plist**: Add `GADApplicationIdentifier` with your AdMob App ID
- [ ] **Info.plist**: Add `SKAdNetworkItems` for AdMob (see [Google's SKAdNetwork IDs](https://developers.google.com/admob/ios/quick-start#update_your_infoplist))
- [ ] **Ad Unit IDs**: Replace test IDs with production IDs in `Core/Ads/AdMobManager.swift > AdUnitID`
  - Rewarded: `ca-app-pub-XXXXX/XXXXX`
  - Interstitial: `ca-app-pub-XXXXX/XXXXX`
  - Banner: `ca-app-pub-XXXXX/XXXXX`
- [ ] **App Tracking Transparency**: Add `NSUserTrackingUsageDescription` to Info.plist
  - EN: "This allows us to show you relevant ads."
  - KO: "관련성 높은 광고를 표시하기 위해 사용됩니다."
  - JA: "関連性の高い広告を表示するために使用します。"
  - ZH: "用于为您展示相关广告。"
  - ES: "Esto nos permite mostrarte anuncios relevantes."

## Build & Archive

- [ ] **Scheme**: Set to Release (not Debug)
- [ ] **Bitcode**: Disabled (Apple deprecated bitcode)
- [ ] **Clean Build**: Product > Clean Build Folder before Archive
- [ ] **Archive**: Product > Archive
- [ ] **Validate**: In Organizer, click "Validate App" before uploading
- [ ] **Upload**: In Organizer, click "Distribute App" > App Store Connect

## App Store Connect — TestFlight

- [ ] **App Record**: Create app in App Store Connect with correct Bundle ID
- [ ] **Build Processing**: Wait for build to finish processing (5-30 min)
- [ ] **Encryption**: Declare "No" for export compliance (no custom encryption used)
- [ ] **Advertising ID (IDFA)**: Declare "Yes" — used by AdMob for ad serving
  - Check: "Serve advertisements within the app"
- [ ] **Test Information**: Add test notes for reviewers
- [ ] **Internal Testing**: Add internal testers (team members)
- [ ] **External Testing**: Submit for Beta App Review if needed

## App Store Connect — Metadata

- [ ] **App Name**: Ranch Legends (or localized variant)
- [ ] **Subtitle**: Per `app-store-descriptions.md`
- [ ] **Description**: Per `app-store-descriptions.md` (5 languages)
- [ ] **Keywords**: Per `app-store-descriptions.md` (5 languages)
- [ ] **Promotional Text**: Per `app-store-descriptions.md`
- [ ] **Screenshots**: Per `app-store-assets.md` (5 screenshots x 2 device sizes x 5 languages)
- [ ] **App Icon**: 1024x1024 uploaded
- [ ] **Category**: Primary: Games > Simulation, Secondary: Games > Casual
- [ ] **Age Rating**: Complete questionnaire per `age-rating-guide.md` — result: 4+
- [ ] **Privacy Policy URL**: Host `privacy-policy.md` content at a public URL
- [ ] **Support URL**: Developer website or support page
- [ ] **Copyright**: "2026 [Developer Name]"
- [ ] **Price**: Free

## Final Checks

- [ ] **No crashes**: Run on physical device (iPhone 12+) for 10+ minutes
- [ ] **All 5 languages**: Switch language in Settings, verify all screens render correctly
- [ ] **Ads load**: Verify banner, interstitial, and rewarded ads display (with test IDs, then production)
- [ ] **Notifications**: Verify local notifications fire (breeding complete, daily reward)
- [ ] **Tutorial**: Fresh install shows tutorial; completing it does not show again
- [ ] **CoreData migration**: Not needed for v1.0 (fresh schema)
- [ ] **Dark mode**: Verify app renders correctly in dark mode (if supported)
- [ ] **Dynamic Type**: Verify text scales reasonably with accessibility settings
