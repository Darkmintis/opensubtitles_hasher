# Example

Interactive demo for `opensubtitles_hasher`. Needs Flutter 3.47 or newer.

```bash
cd example
flutter create . --platforms=android   # once if needed
flutter pub get
flutter run
```

**Android**

- Pick the picker mode: `systemDocuments`, `safFolder` or `mediaStore`
- +/- for min duration and min size
- Filter chips for video types
- **Pick movie + hash** applies your filters

**Other platforms**

- Use **Pick movie + hash** to select a video with the system file dialog
- Enter a filesystem path and tap **Compute hash** to hash a known path
