# Changelog

All notable changes to Aperture Extractor will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-02-07

### Initial Release

#### Added
- **Multi-Library Support**: Extract photos from 5 different library formats:
  - Aperture 3 libraries (.aplibrary)
  - Apple Photos 4-8+ libraries (.photoslibrary)
  - iPhoto 9 libraries (.photolibrary)
  - Adobe Lightroom Classic bundled catalogs (.lrcat)
- **Flexible Selection**: 
  - Multi-select libraries with Cmd+Click and Shift+Click
  - Extract selected libraries or all at once
- **Smart Scanning**:
  - Recursive subfolder scanning
  - Display relative paths for libraries in subdirectories
  - Type filtering with checkboxes (Aperture, Photos, iPhoto, Lightroom)
- **Export Destinations**:
  - Target Folder: Export all libraries to a chosen directory
  - Main Folder: Export to the scanned directory
  - Library's Own Folder: Export next to each source library
  - Automatic duplicate name handling with _1, _2 suffixes
- **Modern UI**:
  - Native SwiftUI interface for macOS
  - Gradient header with icon
  - GroupBox sections for organization
  - Bordered prominent buttons with SF Symbols
  - Live export log with monospaced font
  - Large window size (1100×850) for comfortable use
- **Database Support**:
  - SQLite3 parsing for all supported formats
  - Version detection (Photos v4/v5+, Aperture v3, iPhoto v6-7, Lightroom v99)
  - Smart file path resolution (Masters/, originals/, resources/)
- **Developer Features**:
  - MIT License for open source use
  - Comprehensive README documentation
  - Build script for .app bundle creation
  - Custom rounded icon following Apple guidelines

#### Technical Details
- **Platform**: macOS 12.0 (Monterey) or later
- **Language**: Swift 5.7+
- **Framework**: SwiftUI
- **Database**: SQLite3 C API
- **Architecture**: Single executable with embedded icon
- **Bundle Size**: ~100KB (executable only, excluding icon)

#### Known Limitations
- Lightroom: Only supports bundled catalogs (ignores referenced files)
- Metadata: Does not preserve EXIF, keywords, or ratings (original files only)
- Videos: Exports as-is without transcoding
- Smart Collections: Not supported (manual selection required)
- Album Structure: Flat export, no folder hierarchy preservation

### Security & Privacy
- No network access required
- No data collection or telemetry
- Read-only access to library databases
- Does not modify source libraries
- All processing happens locally

### Acknowledgments
- Database schema knowledge inspired by [osxphotos](https://github.com/RhetTbull/osxphotos) project
- Original concept: Python-based photo extraction tool
- Implementation: Complete native Swift/SwiftUI rewrite

---

## Future Roadmap

See [README.md](README.md#roadmap) for planned features and enhancements.

## Contributing

See [README.md](README.md#contributing) for contribution guidelines.

---

**Note**: This project is not affiliated with Apple Inc. or Adobe Systems. All trademarks are the property of their respective owners.
