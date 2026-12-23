# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

SwiftUICV is a single-target, multiplatform SwiftUI app (iOS, macOS, visionOS), currently at the template stage. It has no tests and no third-party dependencies.

## Build

- From Xcode tooling, prefer the `BuildProject` MCP tool for full builds and `XcodeRefreshCodeIssuesInFile` for quick per-file diagnostics.
- Command line: `xcodebuild -project SwiftUICV.xcodeproj -scheme SwiftUICV -configuration Debug build` (add `-destination` to pick a platform).
- There is no test target yet. If one is added, use Swift Testing (`import Testing`) for unit tests.

## Project file format

- The project uses the new text/JSON-style `SwiftUICV.xcodeproj/project.xcproj` instead of a classic `project.pbxproj`.
- Target membership is folder-based: everything under `SwiftUICV/` is automatically part of the `SwiftUICV` target. Adding a Swift file to that folder is enough; you don't need to edit the project file.
- `PRODUCT_BUNDLE_IDENTIFIER` is still a placeholder (`devplaceholder.…`).

## Code notes

- `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` and approachable concurrency are enabled, so types are main-actor-isolated by default. Use `nonisolated` explicitly for background work.
- `MEMBER_IMPORT_VISIBILITY` is enabled: every file must import the modules whose members it uses.
- The app entry point is `@main struct MyApp` in `SwiftUICV/MyApp.swift`. It wasn't renamed when the project became SwiftUICV.
- `ContentView.swift` uses the `Playgrounds` framework (`#Playground` macro) next to `#Preview`.

## Agent skills

### Issue tracker

Issues are tracked in GitHub Issues, managed with the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Uses the five default triage labels (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.
