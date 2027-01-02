# LifeSquares

**See your goal as a grid of days.** LifeSquares turns a goal with a deadline into a grid where every square is one day — so you always see how much time has passed, how much is left, and whether you're on pace.

<p align="center">
  <img src="docs/media/demo.gif" alt="LifeSquares demo" width="280">
</p>

<p align="center">
  <a href="https://apps.apple.com/pl/app/lifesquares/id6835565640"><img src="https://developer.apple.com/assets/elements/badges/download-on-the-app-store.svg" alt="Download on the App Store" height="44"></a>
</p>

<p align="center">
  <img src="https://github.com/yaroslavgoncharov31-sudo/LifeSquares/actions/workflows/ci.yml/badge.svg" alt="CI">
  <img src="https://img.shields.io/badge/iOS-26%2B-blue" alt="iOS 26+">
  <img src="https://img.shields.io/badge/Swift-6-orange" alt="Swift 6">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License">
</p>

## Screenshots

| Goals | Goal detail | New goal | Home Screen widgets | Lock Screen widgets |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/media/01-goals.png" width="180"> | <img src="docs/media/02-detail.png" width="180"> | <img src="docs/media/03-new-goal.png" width="180"> | <img src="docs/media/04-home-widgets.png" width="180"> | <img src="docs/media/05-lock-screen.png" width="180"> |

## Features

- **Day grid** — every day between start and deadline is a square: past, today, future.
- **Days off** — exclude weekdays (e.g. weekends) and public holidays; progress and forecast count only working days.
- **Public holidays** — loaded for the device's region or a country picked in Settings, where individual holidays can be turned off. Each goal decides whether to count them as days off. Once loaded, they work offline.
- **Milestones** — break a goal into steps and close them as you go.
- **Forecast** — estimates how many working days you need at your current pace. It stays hidden until there's enough data (at least one closed milestone and 20% of working days elapsed), so it doesn't guess from noise.
- **Archive** — finished goals move out of the main list automatically.
- **Widgets** — Home Screen (small, medium, large) and Lock Screen (circular, rectangular, inline), with a configurable goal per widget. The large widget also lists upcoming milestones.
- **Localized** in English, Polish and Russian, including proper plural forms.
- **Accessibility** — VoiceOver labels for grid and stats.

## Architecture

The project is split into two local Swift packages and two targets that consume them (arrows point from a module to what it depends on):

```mermaid
graph TD
    App[LifeSquares app] --> Kit[LifeSquaresKit]
    Widget[Widget extension] --> Kit
    App --> Core[TimeCore]
    Widget --> Core
    Kit --> Core
```

| Module | Responsibility | Depends on |
|---|---|---|
| **TimeCore** | Pure date logic: goal timeline, working-day availability, milestone progress, forecast. Value types only, `Sendable`, no UI and no persistence. | Foundation |
| **LifeSquaresKit** | Shared layer for the app and the widget: SwiftData models (`Goal`, `Milestone`), the shared `ModelContainer` in an App Group, networking, the holiday cache and settings, and the grid UI components. | TimeCore, SwiftData, SwiftUI |
| **LifeSquares** (app) | Feature screens (list, detail, add/edit, archive, settings), MVVM view models, navigation, loading holidays. | LifeSquaresKit, TimeCore |
| **Widget** | Timeline provider, App Intent for goal selection, widget views. | LifeSquaresKit, TimeCore |

**Why this split:**

- **TimeCore has no dependencies on UI or storage**, so the trickiest part of the app — date math — is tested in isolation and runs on macOS with plain `swift test`, without a simulator.
- **The widget and the app share one source of truth.** Models, the data container and the grid view live in `LifeSquaresKit`, so the widget can't drift from the app.
- **Dates are normalized to the start of day through an injected `Calendar`**, never through raw `TimeInterval` arithmetic. That keeps day counting correct across time zones and DST transitions.

## Networking

Public holidays come from the [Nager](https://nagerholidays.com) REST API. The layer is built on `URLSession` and async/await, without third-party libraries:

```mermaid
graph LR
    App[LifeSquares app] --> Repo[HolidayRepository]
    Repo --> Client[HTTPClient] --> API[REST API]
    Repo <--> Store[HolidayStore: JSON files in the App Group]
    Store --> Widget[Widget extension]
```

- **`HTTPClient`** is a protocol with one method that sends a typed `Request<Response>`. `URLSessionHTTPClient` implements it and maps failures to `NetworkError`; a cancelled request is rethrown as `CancellationError`.
- **`HolidayRepository`** checks the cache first and requests only the missing years. An unreadable cache file leads to a new request, and empty responses are not cached.
- **Only the app goes to the network.** The widget reads the cached holidays and never makes requests itself.

## Testing

189 tests written with **Swift Testing**:

- **TimeCore** (~96% coverage) — timeline, availability, forecast, milestone progress, days off.
- **LifeSquaresKit** — SwiftData models and relationships on an in-memory container, grid layout, snapshot text, networking, holiday cache and settings.
- **App** — view models for goal creation and goal detail, holiday settings, country list.

Date tests use a fixed `Calendar` with an explicit time zone, including DST edge cases.

Networking tests never make real requests: the HTTP client runs against a `URLProtocol` stub, and the repository gets a fake `HTTPClient`. They cover cache hits, corrupted cache files, failed requests and cancellation. Cache tests write to temporary directories and settings tests use separate `UserDefaults` suites; both are cleaned up in `deinit`.

GitHub Actions runs the whole test plan on every pull request and every push to `main` and `develop`.

## Tech stack

SwiftUI · SwiftData · WidgetKit · App Intents · URLSession · Swift Concurrency · Swift Testing · Swift Package Manager · String Catalogs · GitHub Actions / Xcode Cloud

## Getting started

**Requirements:** Xcode 27, iOS 26+.

```bash
git clone https://github.com/yaroslavgoncharov31-sudo/LifeSquares.git
cd LifeSquares
open LifeSquares.xcodeproj
```

To run on a device, select your own development team and replace the App Group `group.com.yaroslavgoncharov.LifeSquares` with yours — in both targets' entitlements and in `AppGroupID.swift` in LifeSquaresKit.

**Run tests:**

```bash
# Date logic only, no simulator needed
cd TimeCore && swift test

# Full test plan
xcodebuild test \
  -project LifeSquares.xcodeproj \
  -scheme LifeSquares \
  -testPlan LifeSquaresTestPlan \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## License

The source code is licensed under the [MIT License](LICENSE).

The LifeSquares name, app icon, and App Store materials are not covered by this license and may not be used to publish a copy of the app.

---

Designed and built by **Yaroslav Honcharov** · [LinkedIn](https://www.linkedin.com/in/yaroslav-honcharov-ios/)
