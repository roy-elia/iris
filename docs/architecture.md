---
owner: roy-elia
status: active
last_updated: 2026-11-30
source_of_truth: local
tags: [architecture]
---
# Iris architecture

How the code fits together, written from a static reading of `main` on 2026-11-30. Nothing was built or run. Update this file in place when a component, data flow or invariant changes.

## Targets
| Target | Path | Role |
|---|---|---|
| `DropCore` (library) | `Sources/DropCore/` | File operations, job engine, stores |
| `FileDropUtility` (app) | `Sources/FileDropUtility/` | Menu-bar app, wheel, windows, Services, command line |
| `DropCoreTests` | `Tests/DropCoreTests/` | Unit tests |

Requires macOS 26 (`Package.swift`). The package keeps the older name `FileDropUtility`.

## Entry points
`Sources/FileDropUtility/FileDropApp.swift` checks for command-line use first, then starts the menu-bar app and wires Services, the drag watcher, shelves, updates and watch folders.

| Way in | Path |
|---|---|
| Drag onto the wheel | `Wheel/WheelOverlay.swift` and `DragTrigger.swift`, then `Wheel/WheelDrop.swift` |
| Finder Services | Declared in `scripts/bundle.sh`, handled by `ServiceProvider.swift` |
| Command line (`--run`) | `CommandLineRunner.swift` |
| Watch folders | `Sources/DropCore/WatchFolders.swift`: polling plus file system events; waits for a stable size; writes to `Converted/` and can move inputs to `Originals/` |

## Job flow
`AppModel` perform and run, then `JobEngine`, then `Processor`, then history is recorded. `JobEngine` limits concurrent work (4 quick, 2 heavy by default). Output goes next to the source or to a chosen folder, with Downloads as the fallback; name collisions get a suffix (`OutputNamer.swift`).

## Helper processes
- `ToolRunner.swift` runs ffmpeg, ffprobe, cwebp, `mac` and ExifTool (through `/usr/bin/perl`); cancelling a job terminates them. Debug builds also search `Vendor/out`.
- macOS tools run through the system process wrapper in `DocumentOps.swift`, including `osascript` and `qlmanage`.
- HTML to PDF renders in WebKit (`WebPDF.swift`) with JavaScript disabled and remote requests blocked.

## State
`~/Library/Application Support/FileDropUtility/` holds settings, history (capped at 50) and floating shelves. A few flags are in UserDefaults.

## Permissions and network
- Global mouse monitoring for the drag trigger, optional login item, speech recognition. The build is ad-hoc signed.
- Automation (AppleEvents): some exports run `osascript` to drive Pages, Numbers, Keynote or PowerPoint, so macOS asks for permission to control those apps. `scripts/bundle.sh` sets `NSAppleEventsUsageDescription` for that prompt.
- Network use: speech model download, and an update check that is off by default and needs an HTTPS feed set at build time.

## Invariants
- Converted outputs do not overwrite existing files.
- Some operations do change originals: metadata editing, renames and moves.
- Undo moves the outputs to the Trash. Recipe intermediates are temporary.
- Downloaded helper sources are pinned by hash or commit, and ffmpeg is built LGPL-only (`scripts/fetch-tools.sh`; licences in `NOTICE.md`).

## Build and test
`scripts/test.sh`, `scripts/lint.sh`, `scripts/fetch-tools.sh`, `scripts/bundle.sh`, `scripts/install.sh`. CI (`.github/workflows/ci.yml`) builds and tests but runs neither lint nor the helper fetch; some tests need helper tools, on-device models or live apps and are skipped without them.
