---
owner: roy-elia
status: active
last_updated: 2026-11-30
source_of_truth: local
tags: [index]
---
# docs index

Purpose: shared, durable context for iris. Read this before placing or finding a file.

| File | Summary (one line) | Read when | Owner |
|---|---|---|---|
| `README.md` (repo root) | Features, formats, architecture, download, build, develop, licence | Building or releasing | roy-elia |
| `NOTICE.md` (repo root) | Licence note for the bundled command-line helpers | Releasing or checking licences | roy-elia |
| `LICENSE` (repo root) | MIT licence text | Checking terms | roy-elia |
| `docs/screenshots/` | PNGs rendered by `--snapshot` (wheel, panel, editor) and `demo.gif` from the portfolio demo, for the README | Updating the README | roy-elia |
| `docs/architecture.md` | Components, data flow, state and invariants | Changing structure or tracing how parts connect | roy-elia |

## Where does X go
| I am producing | Put it in | Owning skill | Tracked |
|---|---|---|---|
| File-operation logic | `Sources/DropCore/` | manual | Yes |
| App, wheel, panel and window UI | `Sources/FileDropUtility/` | manual | Yes |
| Unit tests | `Tests/DropCoreTests/` | manual | Yes |
| Icon and sound resources | `Resources/` | manual | Yes |
| Build, install, lint and test scripts | `scripts/` | manual | Yes |
| A decision and its reasoning | `docs/decisions/YYYY-MM-DD-<topic>.md` (created on first use) | manual | Yes |
| Session handoff | `state/iris/HANDOFF.md` (created on first use) | session-handoff | Yes |
| Exploratory draft | `output/` (created on first use) | any | No |
| Scratch or pulled copy of an external page | `temp/` (created on first use) | any | No |

## Sources of truth
| Content | System of record | Role of this repo | Link recorded in |
|---|---|---|---|
| Code, docs, decisions | This repository | Owner record | none |
| Releases | GitHub Releases on roy-elia/iris (per `README.md`) | Link only | `README.md` |
| Tickets and bugs | Not recorded (owner question in `AGENTS.md`) | Unknown | none |

## Rules for this folder
- Every Markdown file here starts with front matter (`templates/front-matter.md` in ai-standards).
- Summaries come before raw sources; raw files go in a `sources/` folder beside their summary.
