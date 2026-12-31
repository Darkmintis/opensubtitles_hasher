# Changelog

All notable changes to this project are documented in this file.

## [1.3.0] - 2026-12-31

### Breaking

- Requires `file_picker` `^13.0.0`. An app that pins 11 or 12 has to upgrade it.
- Requires Flutter 3.38 / Dart 3.10 or newer.

### Fixed

- Android `safFolder`: tapping a subfolder crashed the folder browser.
- Android `mediaStore`: after a denied permission, the fallback picker skipped
  the size and duration filters.
- Android: recreating the activity during a pick returned "cancelled" and lost
  the result.
- File name parser: `The Matrix (1999)` kept no year, numeric titles such as
  `1917` and `2001 A Space Odyssey` came out empty, and title words such as
  `Web` in `Charlottes Web` were cut as release tags.

### Changed

- The folder browser stays in the open folder across rotation.
- Desktop and iOS: `video/*` also offers `m2ts`, `mpg`, `mpeg` and `3gp`, and
  still means all videos when listed with specific types. `video/mp2t` also
  offers `m2ts`.
- The parser handles `S01.E02`, `S01E01E02` and `Season 1 Episode 2`, and cuts
  more release tags.
- Android Gradle script supports AGP 9 built-in Kotlin.
- The example app uses `material_ui`.

## [1.2.1] - 2026-10-13

### Changed

- Raised `file_picker` constraint from `^11.0.0` to `^11.0.3` (latest 11.x).

## [1.2.0] - 2026-09-03

### Added

- Android `MoviePickerMode.safFolder`: branded video-only folder browser after
  a one-time SAF (`OPEN_DOCUMENT_TREE`) grant. No `READ_MEDIA_VIDEO`. Remembers
  the last granted tree for later picks.
- Shared `VideoBrowserRepository` so MediaStore and SAF backends share one
  `MovieBrowserActivity` UI.

### Changed

- Default Android picker mode is `systemDocuments` (Play-safe system file UI).
- Plugin never declares `READ_MEDIA_VIDEO` / `READ_EXTERNAL_STORAGE`. Hosts that
  want `mediaStore` must declare those permissions themselves; otherwise the
  package falls back to `systemDocuments`.
- README documents all three modes, Play guidance, and host-manifest snippets.

### Breaking

- Apps that relied on the old default MediaStore folder browser without
  declaring host storage permissions will now open the system Documents UI.
  Opt into `MoviePickerMode.safFolder` (Play) or `mediaStore` (sideload + host
  permissions) explicitly.

## [1.1.4] - 2026-08-20

### Added

- Post-pick minimum and maximum file-size validation on iOS, macOS, Windows,
  and Linux, matching Android Documents-mode behavior.
- Value equality and `hashCode` for `PickedMovie`.
- Duration range validation for `MoviePickerOptions`.
- `VideoFileNameParser` / `OpenSubtitlesHasher.parseFileName()` to extract a
  search title, year, and SxxExx from a video filename.
- `PickedMovie.searchTitle`, `displayName`, and `parsedName` for title fallback
  search when a hash does not match.
- Optional `accentColorHex` on `MoviePickerOptions` for Android folder-icon
  and highlight color (host apps can theme the picker without changing package
  defaults).
- Looping marquee titles in the Android folder browser when a video or folder
  name is wider than the list row.

### Fixed

- AVI MIME aliases now work consistently in the Dart picker, example app, and
  Android MediaStore folder browser.
- Hashing APIs now report a clear `UnsupportedError` on web.

### Changed

- CI now formats, analyzes, and tests the example app as well as the package.

## [1.1.3] - 2026-08-13

### Fixed

- README install example updated to `^1.1.3`.

## [1.1.2] - 2026-08-13

### Fixed

- Declared iOS, macOS, Windows, and Linux in `pubspec.yaml` via
  `dartPluginClass` so pub.dev lists all supported platforms (not Android only).
  Runtime behavior was already cross-platform; this is a metadata fix.

## [1.1.1] - 2026-08-04

### Fixed

- Android movie folder browser is fully edge-to-edge on Android 15/16:
  `enableEdgeToEdge()`, transparent system bars, and `WindowInsets` handling
  for status bar, navigation/gesture bar, and display cutouts.
- `toolbarColorHex` and `statusBarColorHex` now render as intended in
  edge-to-edge mode (status scrim + toolbar), avoiding toolbar color overrides.
- System bar styling no longer depends on deprecated status bar color behavior.

### Changed

- Folder rows use a modern rounded icon + chevron instead of legacy system
  drawables; icon accent follows `toolbarColorHex` when provided.
- Android build configuration updated for modern targets (`compileSdk 36`) and
  refreshed AndroidX/Material dependencies.

## [1.1.0] - 2026-07-27

### Added

- **Cross-platform picker** - `pickMovie()` and `pickAndHash()` now work on
  Android, iOS, macOS, Windows, and Linux. No `file_picker` code needed in
  your app; the package handles it internally.
- `PickedMovie.effectivePath` - always use this with `computeHashResult`;
  resolves to `uri` on Android (zero-copy) or `path` elsewhere.
- `PickedMovie.path` for non-Android filesystem results.
- Android **folder browser** (`MoviePickerMode.mediaStore`): folders → videos
  only (images/documents never listed); disable via `systemDocuments`.
- `MoviePickerOptions` - override mode, MIME, min/max size, min/max duration
  via constructor or `copyWith` (defaults: folder browser, `video/*`, no limits).
- Filters apply in the MediaStore query so non-matching videos never appear.
- Interactive example app: toggle folder browser, step duration/size, MIME chips
  (Android); cross-platform picker button on all platforms.
- `MovieFilterException` for documents-mode post-pick filter failures.
- `OpenSubtitlesHasher.pickAndHash()` convenience API.
- `PickedMovie.duration` when available (Android folder browser).
- Modular Android Kotlin (`hash/`, `picker/`, `mediastore/`, `ui/`) and Dart
  (`models/`, `platform/`).
- Plugin requests `READ_MEDIA_VIDEO` / storage; falls back to Documents UI if denied.

### Fixed

- Android hashing uses native code only for `content://` URIs; filesystem
  paths use Dart again
- Native hash runs off the UI thread
- Content URI errors no longer fall back to a broken Dart file read
- Kotlin rejects files under 64 KB, matching Dart
- Kotlin chunk summing aligned with the OpenSubtitles reference
- Picker no longer duplicates activity listeners or leaves Futures hanging
- Plugin declares `minSdk 21`

### Docs

- README covers hasher + customizable folder browser picker

## [1.0.0] - 2026-06-14

### Added

- `OpenSubtitlesHasher.computeHash()` and `computeHashResult()` for file paths
  and Android `content://` URIs
- `HashResult` with `toApiMap()` for OpenSubtitles API requests
- `InvalidFileException` for files smaller than 64 KB
- Android native plugin for zero-copy hashing from content URIs
- Pure Dart implementation for filesystem paths on mobile and desktop
