![CI](https://github.com/roy-elia/iris/actions/workflows/ci.yml/badge.svg)

# Iris

A macOS menu-bar utility that converts, compresses, edits and shares files from a radial
wheel. Drop files on its panel, or hold a modifier key while dragging, and the wheel opens
under the pointer.

**[▶ Try the live demo](https://roy-elia.github.io/?demo=iris)** (a simulation that runs in the browser, no Mac needed; the app itself needs macOS) · [Demo walkthrough](#live-demo) · More projects: [roy-elia.github.io](https://roy-elia.github.io)

## At a glance

| | |
|---|---|
| **What it is** | A Mac menu-bar app: drag files and a wheel opens under the pointer to convert, compress, edit or share images, video, audio and PDFs |
| **Why it is interesting** | One gesture covers dozens of file formats. Transcription, summaries, alt text and file-name suggestions run on the Mac through Apple's frameworks, so nothing is uploaded |
| **Built with** | Swift 6, AppKit and SwiftUI, AVFoundation, ImageIO, PDFKit, Apple's FoundationModels; bundled ffmpeg and ExifTool |
| **Quality** | 348 automated tests, run in CI on every pull request and on `main` (two that need apps the CI machine lacks are skipped there) |
| **See it** | [Live demo](https://roy-elia.github.io/?demo=iris) (in the browser, no Mac needed) · [Download the app](#download) · [Build from source](#build-from-source) |

<a href="https://roy-elia.github.io/?demo=iris"><img src="docs/screenshots/demo.gif" alt="Iris demo: a picture is dragged out of a Finder window and the wheel opens under the pointer" width="640"></a>

<p>
  <img src="docs/screenshots/wheel.png" alt="The Convert wheel" width="240">
  <img src="docs/screenshots/panel.png" alt="The files panel" width="240">
</p>
<img src="docs/screenshots/editor.png" alt="The image editor with the Annotate tool open" width="520">

The animation is the recording from the portfolio demo; click it to try the demo. The still screenshots come from the app's own `--snapshot` mode (see Develop).

## Live demo

**[Open the demo](https://roy-elia.github.io/?demo=iris)**. It runs in the browser, so you don't need a Mac. It is a recreation of Iris built from the app's own wheel layout, formats and colours; nothing is uploaded or converted.

1. **Open the wheel.** Click a file in the Finder window, or drag it and hold ⇧, ⌘ or ⌃. The Convert wheel opens under the pointer.
2. **Pick a format.** Choose WEBP. A WebP copy appears next to the original, with a "saved 1 file" notice at the top.
3. **Try the other wheels.** Pick **Tools ⌘** or **Actions ⌃** above the laptop, then click a file again. In the real app you switch wheels by changing the key mid-drag. **Reset** puts the files back.
4. **Watch the real app.** Click **Watch the real app** for a screen recording of Iris on a Mac, in chapters: convert to WebP, switch wheels, strip a photo's metadata, and zip a folder.

## Features

- **Wheels:** Shift opens Convert, Command opens Tools, Control opens Actions. Pressing a
  wheel's key again flips to its next page; saved recipes get their own wheel.
- **Images:** convert, compress (including to a target file size), resize, grayscale,
  replace the background, add a frame, build a collage, make a QR code; an editor with
  adjust, crop, annotate and redact.
- **Video and audio:** convert, compress, split, join, trim, take frame snapshots, extract
  subtitles, redact video regions, bleep audio, edit channels, render an audio visualizer.
- **Documents and data:** convert documents, spreadsheets, subtitles and data files; paste
  text as Markdown.
- **PDF:** merge, split, organize pages, images to PDF, export to TIFF or CBZ.
- **Metadata:** read, edit, copy and strip it.
- **On-device AI:** speech transcription, summaries, alt text and suggested file names
  using Apple's Speech and FoundationModels frameworks (nothing leaves the Mac).
- **Automation:** recipes (saved chains of steps) and watch folders that run a recipe on
  new files.

### Supported formats

The enums in `Sources/DropCore` define these. Some outputs need the bundled helpers.

| Kind | Formats |
|---|---|
| Image | PNG, JPEG, HEIC, AVIF, TIFF, BMP, WebP, GIF, SVG, ICO, ICNS, JPEG 2000, TGA, EXR, RAW, PSD, Netpbm, HDR |
| Video | MP4, MOV, M4V, WebM, MKV, AVI, WMV, FLV, MPEG, TS, M2TS, OGV, VOB, 3GP |
| Audio | MP3, WAV, M4A, AAC, FLAC, AIFF, OGG, Opus, WMA, CAF, AMR, APE, AC3 |
| Document | DOCX, DOC, ODT, RTF, RTFD, TXT, Markdown, HTML, EPUB, Pages, text clippings, web links |
| Office | Keynote, PPT(X), Numbers, XLS(X), ODS, CSV, TSV |
| Data | JSON, CSV, XML, Plist, vCard |
| Subtitles | SRT, VTT, ASS, SSA, SMI, LRC |

## Architecture

```mermaid
flowchart LR
  UI["FileDropUtility<br/>(AppKit + SwiftUI)"] --> Trigger["DragTrigger<br/>WheelHitTest"]
  UI --> Engine["JobEngine"]
  Engine --> Ops["*Ops.swift<br/>(per area)"]
  Ops --> Tools["ToolRunner<br/>ffmpeg, cwebp, ExifTool"]
  Ops --> System["System frameworks<br/>ImageIO, PDFKit, AVFoundation"]
```

- **`DropCore`** (`Sources/DropCore`) is the testable core with no UI: one `*Ops.swift`
  per area (image, video, audio, PDF, metadata, and so on), models, stores and recipes.
- **`FileDropUtility`** (`Sources/FileDropUtility`) is the UI target: the wheel, panel,
  editors, windows and design tokens. The package, library and executable keep the target
  name `FileDropUtility`; the product is called Iris.
- **`JobEngine`** runs `Job`s with progress, cancellation and a smaller concurrency limit
  for heavy media jobs.
- **Wheel hit testing:** `WheelHitTest.segment` maps a pointer offset to a wheel segment
  (clockwise from the top, with a centre hole and a little slack past the rim).
  `DragTrigger` decides when the wheel opens, switches and closes from sampled mouse,
  modifier and drag-pasteboard state. Both are pure, so they are unit tested.
- **Bundled tools:** `scripts/fetch-tools.sh` downloads ffmpeg (built LGPL-only), LAME,
  libvpx, the AMR codecs, cwebp, ExifTool and Monkey's Audio, checks each against a
  pinned SHA-256 and builds them. `ToolRunner` runs them as child processes.

## Requirements

A Mac with Apple silicon running macOS 26 or later. Building needs Swift 6.2
(Command Line Tools are enough; Xcode is optional).

## Download

1. Download `Iris-<version>.zip` from the latest
   [release](https://github.com/roy-elia/iris/releases) and unzip it.
2. Move `Iris.app` to Applications and open it.
3. The app isn't notarized, so the first time macOS says it can't verify it. Open
   **System Settings › Privacy & Security**, scroll to Security and click **Open Anyway**
   next to Iris. You only do this once.

## Build from source

```bash
git clone https://github.com/roy-elia/iris.git
cd iris
scripts/install.sh --install
```

`scripts/install.sh` checks your Mac, then runs `scripts/fetch-tools.sh` (about 5 minutes,
once; output goes in `Vendor/`), runs `scripts/bundle.sh` to build `dist/Iris.app` with the
helpers inside, and with `--install` copies it to `/Applications` (or `~/Applications`).
Leave out `--install` to only build `dist/Iris.app`. A build made on your own Mac opens
without the Gatekeeper step above.

## Develop

```bash
swift build              # debug build
scripts/test.sh          # swift-testing suite (tool tests skip if Vendor/out is missing)
scripts/lint.sh          # swift-format lint (scripts/lint.sh --fix to reformat)
.build/debug/FileDropUtility --snapshot /tmp/iris-snaps   # render every screen to PNGs
```

The suite has 348 `@Test` cases in 35 files under `Tests/DropCoreTests`. `scripts/test.sh`
wraps `swift test`; without Xcode it adds the Command Line Tools' swift-testing paths. The
snapshot mode is debug-only, accepts `--only <name>` to render one screen, and needs Screen
Recording permission for the app that runs it.

## Licence

Iris is released under the [MIT licence](LICENSE). The bundled helpers keep their own
licences (ffmpeg is built LGPL-only); see [NOTICE.md](NOTICE.md). They ship inside the app
in `Iris.app/Contents/Resources/Licenses`.
