# Repository Guidelines

## Startup Context Order
When starting work in this repo, read context in this order:
1. `~/.claude/` internal `.md` files (personal global instructions)
2. Project root `.md` files (`AGENTS.md`, `CLAUDE.md`, `HANDOFF-*.md`)
3. Relevant files under `docs/`

Conflict priority:
- direct user instruction > `AGENTS.md` > `CLAUDE.md` > other docs

## Project Structure & Module Organization
Main app code lives in `ios/RanchLegends/` and follows a feature + core split:
- `App/`: app entry and root composition (`RanchLegendsApp.swift`, `ContentView.swift`)
- `Core/`: engines, models, persistence, rendering, managers, and shared design tokens
- `Features/`: SwiftUI screens by domain (`Farm`, `Breeding`, `Auction`, `Bestiary`, etc.)
- `Resources/`: runtime data and localization (`Data/*.json`, `Localizable/*.lproj`)
- `Tests/`: unit tests (`EngineTests`, `RenderingTests`)

Planning and product docs are under `docs/`. `backend/` is currently empty; this app runs offline.

## Build, Test, and Development Commands
- `xcodegen generate --spec ios/project.yml`: regenerate the Xcode project after editing `project.yml`.
- `xcodebuild -project ios/RanchLegends.xcodeproj -scheme RanchLegends -destination 'platform=iOS Simulator,name=iPhone 16' -configuration Debug build`: CLI simulator build.
- `xcodebuild -project ios/RanchLegends.xcodeproj -scheme RanchLegends -destination 'platform=iOS Simulator,name=iPhone 16' test`: run unit tests from CLI.
- `xcrun simctl list devices booted`: find booted simulator UDID for install/launch workflows.

## Coding Style & Naming Conventions
Use Swift 5.9 conventions with 4-space indentation and Xcode formatting defaults.
- Types/protocols: `UpperCamelCase`
- Functions/vars/properties: `lowerCamelCase`
- Enums: singular names; cases in `lowerCamelCase`
- One primary type per file; file name matches type (`BreedingEngine.swift`)

Keep business logic in `Core/Engine` and call it from ViewModels, not directly from Views.
Avoid hardcoded UI strings; use localized keys in all `*.lproj/Localizable.strings` files.
When behavior/spec changes in code, update the relevant `.md` docs in the same task.

## Testing Guidelines
Framework: `XCTest` (see `ios/RanchLegends/Tests`).
- Name tests `test<Behavior><ExpectedResult>()`.
- Prefer deterministic assertions for engines and renderer output.
- Run full suite before PR; include simulator/device used in notes when relevant.

## Commit & Pull Request Guidelines
Git history is not available in this workspace snapshot, so use a consistent convention:
- Commit format: `type(scope): summary` (e.g., `feat(breeding): add pity reset for combo switch`).
- Keep commits focused and buildable.

PRs should include:
- what changed and why
- impacted modules/paths
- test evidence (`xcodebuild ... test` output summary)
- screenshots/video for UI changes
- linked issue or task reference
