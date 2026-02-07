# Aperture Extractor

**Double-click `Aperture Extractor.app` to run!**

## What This App Does

This native macOS app extracts photos from Apple Photos libraries:

1. **Choose Directory** - Select a folder containing `.photoslibrary` files
2. **Auto-scan** - App finds all Photos libraries
3. **Export All** - Click to extract photos to named folders

## Features

- ✅ Exports original photos
- ✅ Exports edited versions (when available)
- ✅ Handles Live Photos (image + video)
- ✅ Batch processes multiple libraries
- ✅ Real-time progress logging

## Quick Start

```bash
# Just double-click in Finder:
open "Aperture Extractor.app"

# Or from terminal:
./"Aperture Extractor.app"/Contents/MacOS/ApertureExtractor
```

## Rebuilding

If you modify the Swift source code:

```bash
./build_app.sh
```

This creates a fresh `Aperture Extractor.app` bundle.

## Output

Files are exported to: `<LibraryName>/` (in the directory you selected)

- Edited photos: `filename_edited.jpg` (or .heic)
- Live Photos: `filename.jpg` + `filename.mov`
- Videos: `filename.mp4` (or .mov)

## Requirements

- **macOS**: 12.0+ (Monterey or later)
- **Photos**: Compatible with all versions (Sierra to Sequoia)

---

**Ready to use!** Just double-click `Aperture Extractor.app` above.
