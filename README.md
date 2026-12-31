# opensubtitles_hasher

[![pub.dev](https://img.shields.io/pub/v/opensubtitles_hasher.svg)](https://pub.dev/packages/opensubtitles_hasher)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Pick a video and get its OpenSubtitles hash in one call, on Android, iOS, macOS, Windows and Linux.

- **Reads only 128 KB**, whatever the file size
- **Built-in picker**, so you write no picker code
- **Play-safe by default**: Android uses the system Documents UI (no `READ_MEDIA_VIDEO`)
- **Optional video browser** on Android after a one-time folder grant
- **No file copy on Android**: `content://` URIs are hashed in place by native Kotlin

## Why this package

| Package | What it is | Choose it when |
|---------|------------|----------------|
| `opensubtitles_hasher` | Hash, video picker, filename parser | A Flutter app has to let the user choose a video, especially on Android |
| [`opensubtitles_hash`](https://pub.dev/packages/opensubtitles_hash) | Pure Dart hash | You already have the file and do not want a plugin or a picker |
| [`opensubtitles_dart`](https://pub.dev/packages/opensubtitles_dart) | OpenSubtitles API client | You need to search or download subtitles. It can be used together with this package |

This package does not call the OpenSubtitles API. It produces the values the API asks for.

---

## Install

```yaml
dependencies:
  opensubtitles_hasher: ^1.3.0
```

Requires Flutter 3.38 or newer.

---

## Quickstart

```dart
import 'package:flutter/foundation.dart';
import 'package:opensubtitles_hasher/opensubtitles_hasher.dart';

/// Call this from a button's `onPressed`.
Future<void> pickAndPrintHash() async {
  final picked = await OpenSubtitlesHasher.pickAndHash();
  if (picked == null) return; // user cancelled

  debugPrint(picked.hash.hash); // 16 hex characters
  debugPrint('${picked.hash.toApiMap()}'); // {moviehash, moviebytesize}
  debugPrint('${picked.movie.searchTitle}'); // for a text search fallback
}
```

### Just pick

```dart
final movie = await OpenSubtitlesHasher.pickMovie();
if (movie == null) return; // user cancelled

final result = await OpenSubtitlesHasher.computeHashResult(movie.effectivePath);
```

### Just hash (path you already have)

```dart
final result = await OpenSubtitlesHasher.computeHashResult('/path/to/movie.mkv');
debugPrint(result.hash);
debugPrint('${result.toApiMap()}');
```

---

## Platform behaviour

| Platform | Picker | Hash |
|----------|--------|------|
| Android | See [Android picker modes](#android-picker-modes) below | Native Kotlin (zero-copy `content://`) |
| iOS / macOS / Windows / Linux | System file dialog (video extensions) | Pure Dart |
| Web | Not supported | Not supported |

On other platforms the system file dialog ([`file_picker`](https://pub.dev/packages/file_picker) 13)
filters by video extension. Size limits are checked right after selection.
Duration limits are not enforced there, because the dialog gives no duration.

Setup on these platforms:

- **macOS**: a sandboxed app needs the
  `com.apple.security.files.user-selected.read-only` entitlement.
- **Android**: nothing to add for the default mode. The library builds with
  `compileSdk 36` and `minSdk 21`, with or without AGP 9 built-in Kotlin.

---

## Android picker modes

Choosing a mode in Dart **does not** change which permissions land in your AAB.
Permissions come only from merged manifests. **This plugin never declares
`READ_MEDIA_VIDEO`.**

| Mode | Play Store | Custom UI | Permission |
|------|------------|-----------|------------|
| `systemDocuments` (**default**) | Yes | No (system UI) | None |
| `safFolder` | Yes | Yes (branded, video-only) | Folder grant via SAF |
| `mediaStore` | Usually no | Yes (whole-device MediaStore) | Host app must declare storage / `READ_MEDIA_VIDEO` |

### Default — system Documents UI

```dart
await OpenSubtitlesHasher.pickMovie(); // MoviePickerMode.systemDocuments
```

One system file dialog. Google Play safe.

### Recommended branded UI — SAF folder browser

User grants a Movies / Downloads folder once; your themed folder → video list
opens. The grant is remembered for later picks.

```dart
await OpenSubtitlesHasher.pickMovie(
  options: MoviePickerOptions.defaults.copyWith(
    mode: MoviePickerMode.safFolder,
    minDuration: Duration(minutes: 30),
    toolbarColorHex: '#1F6FEB',
    toolbarOnColorHex: '#FFFFFF',
    statusBarColorHex: '#174EA6',
    accentColorHex: '#58A6FF',
  ),
);
```

### Legacy — MediaStore (host permission required)

Use only for sideload / non-Play builds. Add permissions in **your app**
manifest (not this plugin):

```xml
<uses-permission android:name="android.permission.READ_MEDIA_VIDEO" />
<uses-permission
    android:name="android.permission.READ_EXTERNAL_STORAGE"
    android:maxSdkVersion="32" />
```

```dart
await OpenSubtitlesHasher.pickMovie(
  options: MoviePickerOptions.defaults.copyWith(
    mode: MoviePickerMode.mediaStore,
  ),
);
```

When `mediaStore` is selected, the plugin requests the runtime permission.
If the host never declared it, or the user denies, the package falls back to
`systemDocuments`.

---

## Options reference

```dart
await OpenSubtitlesHasher.pickMovie(
  options: MoviePickerOptions.defaults.copyWith(
    mode: MoviePickerMode.safFolder,
    mimeTypes: ['video/mp4', 'video/x-matroska'],
    minSizeBytes: 50 * 1024 * 1024,
    minDuration: Duration(minutes: 30),
    toolbarColorHex: '#1F6FEB',
    toolbarOnColorHex: '#FFFFFF',
    statusBarColorHex: '#174EA6',
    accentColorHex: '#58A6FF',
  ),
);
```

| Option | What it does |
|--------|--------------|
| `mode` | `systemDocuments` · `safFolder` · `mediaStore` |
| `mimeTypes` | Which video types to show (default: `video/*`) |
| `minSizeBytes` / `maxSizeBytes` | Size limits (`null` = off) |
| `minDuration` / `maxDuration` | Duration limits (`null` = off) |
| `toolbarColorHex` | Folder browser toolbar colour (`safFolder` / `mediaStore`) |
| `toolbarOnColorHex` | Toolbar title + icon colour |
| `statusBarColorHex` | Status bar colour for the picker screen |
| `accentColorHex` | Folder icon / highlight colour |
| `takePersistablePermission` | Keep URI readable later (Documents / SAF) |

---

## PickedMovie

```dart
final movie = await OpenSubtitlesHasher.pickMovie();
if (movie != null) {
  movie.effectivePath; // pass this to computeHashResult - works on all platforms
  movie.uri;           // Android content:// URI (null on other platforms)
  movie.path;          // Filesystem path (iOS, macOS, Windows, Linux)
  movie.name;          // Display name
  movie.size;          // Bytes (if reported)
  movie.duration;      // Duration (Android folder browsers when available)
}
```

Always use `effectivePath` with `computeHashResult` - it picks `uri` on Android (zero-copy) or `path` elsewhere.

`movie.searchTitle` is a cleaned title from the filename (`The.Matrix.1999.1080p.mkv` → `The Matrix`). Use it for an OpenSubtitles text search when the hash has no match. `movie.parsedName` also gives `year`, and `season` and `episode` for `S01E02`, `1x02` and `Season 1 Episode 2` names. Parsing is a best effort: let the user edit the search text. On Android it needs the file name, so it returns null if the provider reports none.

---

## API reference

| Method | What |
|--------|------|
| `pickMovie({options})` | Pick a movie on any platform → `PickedMovie?` |
| `pickAndHash({options})` | Pick + hash in one call → `({PickedMovie, HashResult})?` |
| `computeHashResult(pathOrUri)` | Hash + size + `toApiMap()` |
| `computeHash(pathOrUri)` | Hash string only |
| `computeHashSync(path)` | Synchronous Dart hash (filesystem paths only) |
| `computeFileHash(file)` | Hash string from a `File` object |
| `isValidHash(hash)` | True if 16 lowercase hex chars |
| `isContentUri(path)` | True if `content://` URI |
| `parseFileName(name)` | Title, year, season, episode from a filename |

**Types:** `HashResult`, `PickedMovie`, `ParsedVideoName`, `MoviePickerOptions`, `MoviePickerMode`, `InvalidFileException`, `MovieFilterException`.

---

## Error handling

```dart
try {
  await OpenSubtitlesHasher.pickAndHash();
} on MovieFilterException catch (e) {
  // The picked file failed a size or duration filter.
  debugPrint('${e.code}: ${e.message}'); // TOO_SMALL, TOO_SHORT, ...
} on InvalidFileException catch (e) {
  debugPrint(e.message); // smaller than 64 KB, cannot be hashed
} on FileSystemException catch (e) {
  debugPrint(e.message); // missing or unreadable file (import dart:io)
} on PlatformException catch (e) {
  debugPrint('${e.code}: ${e.message}'); // picker error (import services.dart)
}
```

On the web, picking and hashing throw `UnsupportedError`.

---

## How the hash works

OpenSubtitles identifies files with a tiny checksum:

```
hash = fileSize
     + sum(first 64 KB as little-endian uint64)
     + sum(last  64 KB as little-endian uint64)
→ 16 lowercase hex digits
```

Only **128 KB** is read regardless of file size. Files under 64 KB raise `InvalidFileException`.

---

## Release and safety notes

- The plugin declares no storage or media permission.
- `mediaStore` mode needs permissions that Google Play restricts. Use
  `systemDocuments` or `safFolder` for Play builds.
- The hash identifies a file, it is not a security checksum.

## Limitations

- No web support.
- Duration filters work on Android only.
- The picker returns one file.
- On iOS the system dialog may copy the video into the app's temporary
  directory before returning it, which costs time and space for large files.
- `safFolder` groups videos by the granted folder and its direct subfolders;
  deeper videos appear under their first-level subfolder.

## Possible future work

- OpenSubtitles API search (by hash, then by title).

---

## Try the example

```bash
cd example
flutter run
```

The example uses `material_ui` and needs Flutter 3.47 or newer. The package
itself does not depend on a Material library.

On Android: pick a mode (`systemDocuments` / `safFolder` / `mediaStore`), step min duration / min size, pick video types, then tap **Pick movie + hash**.

---

## License

MIT - see [LICENSE](LICENSE).
