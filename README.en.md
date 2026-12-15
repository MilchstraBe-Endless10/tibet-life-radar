<p align="center"><img src="assets/logo.png" alt="Tibet Life Radar mountain and sun logo" width="96"></p>
<h1 align="center">Tibet Life Radar</h1>
<p align="center">Two hours in Lhasa, ¥50 to spend, going solo. What’s on tonight?</p>
<p align="center"><a href="README.md">简体中文</a> · <strong>English</strong> · <a href="docs/screens.jpg">16 screens</a> · <a href="docs/devices.md#english">Device testing</a> · <a href="LICENSE">MIT</a></p>

<p align="center"><strong><a href="https://github.com/MilchstraBe-Endless10/tibet-life-radar/releases/download/v0.1.0/tibet-life-radar-v0.1.0.apk">Download Android preview APK · v0.1.0</a></strong> · <a href="https://github.com/MilchstraBe-Endless10/tibet-life-radar/releases/tag/v0.1.0">Release notes and SHA-256</a></p>
<p align="center">Android 7.0+ · 59 MiB · Signed with a debug certificate</p>

On your Android phone, tap the download link above, open the APK and follow the installation prompts. No build tools are required.

Tibet Life Radar helps residents and visitors choose local events and places that fit their time, location and budget. In the Lhasa pilot, you can find a street concert, check whether you need a reservation and save a nearby teahouse for later.

![Flutter screens showing the home feed, tonight’s events, event details and local creators](docs/overview.jpg)

**0.1.0 · Offline demo**　The app UI is in Simplified Chinese. The sample clock is fixed at 18:45 on Friday, March 15. Events, prices, weather, distances, verification labels and people are fictional examples. The illustrated map and listings cannot be used for travel or actual bookings.

## Walkthrough

1. Choose your area, interests and budget or skip onboarding. On Home, tap 今晚有什么 (Tonight). Filter by 免费 (free) and 一个人也行 (solo friendly).
2. Open 八廓街 · 街头音乐会 (Barkhor Street Concert). Check time, location, booking requirements and source. Tap the heart, then 加入小行程 (Add to itinerary). Use the bookmark on the itinerary page to save the route.
3. Try 日落 (sunset) or 今晚免费 (free tonight) in Search. Open 附近的小店 (Nearby shops) to find a teahouse. The list icon next to recommendations switches to a schedule.
4. Follow a creator or comment in 社区 (Community). Submit and withdraw a sample event in 发布 (Publish). Review 收藏 (Saved) and change preferences in 我的 (Profile).

All changes stay on the device. Publishing and reporting simulate submission. Subscription switches do not deliver notifications. There is no backend, account sync, online AI, location access, turn-by-turn navigation or payment service. Clearing app data or reinstalling may erase local records. Avoid sensitive information.

## How it works

A single Flutter and Dart client shares its screens across Android and iOS. It uses Material 3, Flutter’s built-in state notifications and local key-value storage. There is no network layer or external API protocol.

```mermaid
flowchart LR
  A["Root · startup and five actions"] --> B["Screens and sheets"]
  B --> C["Filter.accepts · local rules"]
  D["Item · sample catalog"] --> C
  C --> B
  B --> E["Radar · update favorites and preferences"]
  E --> F["SharedPreferences · device storage"]
  E --> G["Scope · notify subscribers"]
  G --> B
```

| Module | Implementation |
| --- | --- |
| [Startup and state](lib/main.dart) | Loads SharedPreferences before runApp. Root chooses splash, onboarding or home. IndexedStack retains tab state and the central action opens a publishing form. |
| [Catalog](lib/catalog.dart) | Item represents an event or place. Filter matches dates, distance, price, area and keywords. Local rules handle combinations such as “free tonight”. Default browsing excludes canceled, full and unverified listings. |
| [UI primitives](lib/ui.dart) | Shared colors, brush headings, cards, tags and buttons. Navigator pushes detail routes. Modal bottom sheets present options. |
| [Home](lib/home.dart) · [Discovery](lib/discover.dart) · [Details](lib/detail.dart) | Shortcuts, search, schedule, map, event and place details, itinerary. |
| [Community](lib/community.dart) · [Personal](lib/personal.dart) | Creators, posts, saved items, publishing and profiles. |
| [Tests](test/radar_test.dart) | In-memory preferences, filter assertions and interaction tests at five window sizes. |

For example, tapping a heart passes the event ID to `Radar.toggle`, which updates the stored list and calls `notifyListeners()`. Both the detail and Saved screens subscribe through `Scope`. To add a fixture, create an Item with a unique ID, include a matching WebP in assets and add tests for new filter rules.

## Run locally

Development used Flutter 3.50.3, Dart 3.14.3, JDK 21, Android SDK 36 and NDK 28.2.13676358. Configure Flutter and Android tools, start an emulator or attach an authorized test phone, then run these commands at the repository root. The [RTK](https://github.com/rtk-ai/rtk) prefix is optional. Omit `rtk` if you do not use it.

```sh
rtk flutter doctor -v
rtk flutter pub get
rtk flutter devices
rtk flutter run
```

With multiple devices, use `rtk flutter run -d DEVICE_ID` and the ID shown above. The iOS project requires macOS and Xcode. Its build has not been verified.

```sh
rtk flutter analyze --no-pub
rtk flutter test --no-pub
rtk flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. The application ID is `com.nuolingkang.tibet_life_radar`. Release builds currently use a local debug certificate for testing. Configure your own release signing before distribution. Normal tests need no external fonts. The optional capture mode uses local development fonts.

## License and artwork

Original code is under the [MIT License](LICENSE). The logo, app icons, demo images and screenshots are outside the MIT license. See the [font license](assets/MaShanZheng-OFL.txt) and [artwork, brand and dependency notices](NOTICE.md). For bug reports, include the device model, OS version, steps to reproduce and a redacted screenshot.
