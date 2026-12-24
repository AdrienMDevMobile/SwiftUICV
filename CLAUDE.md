# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

SwiftUICV is a native SwiftUI app for iPhone only, portrait only, iOS 17.0 minimum, Swift 6, in French. It has no third-party dependencies. Two targets: the `SwiftUICV` app and the `SwiftUICVUITests` UI tests.

## Build

- From Xcode tooling, prefer the `BuildProject` MCP tool for full builds and `XcodeRefreshCodeIssuesInFile` for quick per-file diagnostics.
- Command line: `xcodebuild -project SwiftUICV.xcodeproj -scheme SwiftUICV -destination 'platform=iOS Simulator,name=iPhone 17' build`.

## Tests

- XCUITest only, in `SwiftUICVUITests/`. No Swift Testing and no unit-test target.
- Run them: `xcodebuild test -project SwiftUICV.xcodeproj -scheme SwiftUICV -destination 'platform=iOS Simulator,name=iPhone 17' -parallel-testing-enabled NO`.
- One test: add `-only-testing:SwiftUICVUITests/ScreenStateTests/testErrorPage`.

## Project file format

- The project uses the JSON-style `SwiftUICV.xcodeproj/project.xcproj` instead of a classic `project.pbxproj`. Edit it with `xcrun xcodeproj` (targets, groups, settings), then normalize it with `xcrun xcprojformatter --update SwiftUICV.xcodeproj`.
- Target membership is folder-based: everything under `SwiftUICV/` belongs to the app target and everything under `SwiftUICVUITests/` to the test target. Adding a file to the folder is enough; you don't need to edit the project file.
- The scheme is auto-generated, not shared. `test-host-target` on the test target is what makes it run the UI tests.
- Platform, Swift version and deployment target are set once, at project level.
- `PRODUCT_BUNDLE_IDENTIFIER` is still a placeholder (`devplaceholder.…`).

## Code notes

- In the app target, `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` and approachable concurrency are enabled, so types are main-actor-isolated by default. Use `nonisolated` explicitly for background work. The test target keeps the default isolation: mark test methods `@MainActor`.
- `MEMBER_IMPORT_VISIBILITY` is enabled in the app target: every file must import the modules whose members it uses.
- Each feature has `Domain/`, `Data/` and `UI/`. Its real repository goes through `CachedLoader`, its screen through `LoadableView`, both in `Core/`.
- Colours, server HTML, dates and durations come from `Core/`: `Palette`, `AttributedString(lightHTML:)`, `Calendar.paris`, `PeriodText`.
- Paged cards go through `Carousel` (`Core/`): full screen width, each card fills the proposed height.
- Remote images go through `RemoteImage` (`Core/`), sized by the caller. Its `loadImage` function comes from the `Environment`; set it to `UITestScenario.grayImage` in previews.
- `-uiTestScenario content|error|loading` (Debug only) replaces the repositories with the fakes in `Testing/`, without SwiftData or network.
- UI strings are manual keys in `Localizable.xcstrings` (French only), used through generated symbols: `Text(.errorPage)`.
- The app entry point is `@main struct MyApp` in `SwiftUICV/MyApp.swift`.

## Agent skills

### Issue tracker

Issues are tracked in GitHub Issues, managed with the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Uses the five default triage labels (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.
