# Aperture Extractor

A native macOS application for extracting photos from Apple Photos, Aperture, iPhoto, and Lightroom Classic libraries.

![macOS](https://img.shields.io/badge/macOS-12.0+-blue)
![Swift](https://img.shields.io/badge/Swift-5.7+-orange)
![License](https://img.shields.io/badge/license-MIT-green)

## ⚠️ Disclaimer

**THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.**

This tool extracts photos from libraries but **does not modify source libraries**. Your original libraries remain untouched. However:
- **Always backup your photo libraries before use**
- Test on a small library first
- Verify exported photos before deleting originals
- The authors are not responsible for any data loss

## Supported Libraries

### ✅ Fully Supported

1. **Aperture 3** (`.aplibrary`)
   - Apple's professional photography application (discontinued 2015)
   - Extracts original masters and edited versions
   - Preserves file metadata and Live Photos

2. **iPhoto 9** (`.photolibrary`, `.iphotolibrary`, `.migratedphotolibrary`)
   - Apple's consumer photo management app (discontinued 2015)
   - Predecessor to the Photos app
   - Full extraction of originals and edits

3. **Photos 5-8+** (`.photoslibrary`)
   - Modern Apple Photos (macOS Catalina through Sequoia)
   - Supports current Photos library format
   - Extracts originals, edited versions, and Live Photos

4. **Photos 4** (`.photolibrary`)
   - Legacy Apple Photos (macOS Mojave and earlier)
   - Older Photos library format
   - Complete export functionality

5. **Lightroom Classic** (`.lrcat` - bundled catalogs only)
   - Adobe Lightroom Classic catalogs with bundled photos
   - **Note**: Only supports catalogs where photos are stored within or relative to the catalog
   - Non-bundled catalogs (with photos in external locations) are not supported

## Features

### 🔍 Smart Library Detection
- **Recursive scanning**: Finds libraries in all subfolders
- **Type filtering**: Select which library types to search for
- **Multi-library support**: Handle multiple libraries in the same scan
- **Path display**: Shows relative paths for libraries in subdirectories

### 📤 Flexible Export Options

**Export Destinations:**
1. **Target Folder** - Choose any folder for extracted photos
2. **Main Folder** - Extract to the scanned directory
3. **Library's Own Folder** - Extract next to each library

**Selection Options:**
- **Extract Selected** - Export only chosen libraries
- **Extract All** - Batch export all found libraries
- Multi-select with Cmd+Click or Shift+Click

### 📁 Smart File Handling
- **Duplicate detection**: Automatically appends `_1`, `_2`, etc. for libraries with same name
- **Originals extraction**: Exports untouched master files
- **Edited versions**: Extracts rendered/adjusted photos when available
- **Live Photos**: Preserves both image and video components
- **Metadata preservation**: Maintains file timestamps and attributes

### 🎨 User Interface
- Native SwiftUI macOS application
- Real-time progress logging
- Library type indicators and icons
- Selection counter and state tracking
- Monospaced log for easy reading

## Installation

1. Download `Aperture Extractor.app`
2. Move to your Applications folder (optional)
3. Double-click to launch
4. If macOS blocks it (unsigned app):
   - Right-click → Open
   - Click "Open" in the security dialog

## Usage

### Basic Workflow

1. **Choose a Directory**
   - Click "Choose Directory…"
   - Select a folder that contains or might contain photo libraries
   - Subdirectories will be scanned recursively

2. **Filter Library Types** (optional)
   - Check/uncheck library types to include in scan
   - Changes trigger an automatic rescan

3. **Select Libraries**
   - Click on libraries to select them
   - Use Cmd+Click for multi-select
   - Use Shift+Click for range selection

4. **Choose Export Destination**
   - **Target Folder**: Click "Choose Target Folder…" and select destination
   - **Main Folder**: Uses the scanned directory
   - **Library's Own Folder**: Extracts next to each library

5. **Export**
   - Click "Extract Selected" for chosen libraries
   - Click "Extract All" to export everything found

### Example Scenarios

**Migrating from Aperture to modern solution:**
```
1. Select scan directory: /Users/YourName/Pictures
2. Enable only "Aperture 3"
3. Select target folder: /Volumes/External/Extracted Photos
4. Select libraries or use "Extract All"
5. Photos extracted to separate folders by library name
```

**Extracting from multiple old iPhoto libraries:**
```
1. Select directory with old backups
2. Enable "iPhoto 9" and "Photos 4"
3. Choose "Library's Own Folder" mode
4. Select specific libraries to extract
5. Each library extracts to its own location
```

**Backing up current Photos library:**
```
1. Select ~/Pictures as scan directory
2. Enable "Photos 5-8+"
3. Choose target folder on external drive
4. Extract selected library
```

## Library Structure

### After Extraction
```
ExportedLibraryName/
├── photo1.jpg          (original)
├── photo1_edited.jpg   (if edited)
├── photo2.mov          (Live Photo video)
├── photo2.heic         (Live Photo image)
└── ...
```

### Lightroom Classic Notes
- Only bundled catalogs are supported
- Catalog must have photos stored with relative paths
- Check Lightroom's "Copy photos to catalog" or "Move photos to catalog" settings
- Non-bundled catalogs will show database errors

## Technical Details

### Database Support
- **Aperture**: `Library.apdb` (RKVersion/RKMaster tables)
- **iPhoto**: `Library.apdb` or `iPhotoMain.db`
- **Photos 5+**: `Photos.sqlite` (ZASSET tables)
- **Photos 4**: `photos.db` (RKVersion/RKMaster)
- **Lightroom**: `.lrcat` SQLite (Adobe_images/AgLibraryFile)

### Performance
- Processes hundreds of photos per second
- Progress updates every 100 files
- Autoreleasepool for memory efficiency
- Multithreaded scanning and export

### Limitations
- **Lightroom**: No support for smart previews or develop settings
- **Photos**: Some complex edits may not export (system limitation)
- **All**: Deleted/missing photos are skipped
- **All**: Hidden photos in Photos libraries are excluded

## Requirements
- macOS 12.0 (Monterey) or later
- Apple Silicon or Intel Mac
- Read access to photo libraries

## Building from Source

```bash
cd swiftui_aperture_extractor
./build_app.sh
```

Built app: `Aperture Extractor.app`

### Development
```bash
# Compile only
swift build -c release

# Run tests
swift test_extract.swift
```

## Troubleshooting

**"Failed to open database"**
- Ensure library is not corrupted
- Check you have read permissions
- For Lightroom: Verify catalog is bundled

**"No libraries found"**
- Check library type filters are enabled
- Ensure extensions match (.aplibrary, .photolibrary, etc.)
- Try scanning parent directory

**Missing photos in export**
- Some photos may be marked as missing in database
- Check original library for missing files
- Verify Masters/originals folders exist

**Duplicate library names**
- App automatically handles this
- Adds _1, _2, etc. to folder names
- Check log for actual export paths

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Download

- Download the latest DMG from the Releases page: https://github.com/<your-repo>/releases
- Example asset: `Aperture-Extractor-1.0.dmg`

Note: Do not commit the .app or .dmg files into the repository. Use Releases to publish the DMG.

## Screenshots

Main window (compact export destination layout):

![Main window](docs/screenshots/screenshot.png)


### Third-Party Acknowledgments

- **SQLite3**: Public Domain
- **Swift and SwiftUI**: Apple Inc.
- **osxphotos**: Database schema knowledge inspired by [RhetTbull/osxphotos](https://github.com/RhetTbull/osxphotos) (MIT License)

## Contributing

Contributions are welcome! Here's how you can help:

1. **Report Issues**: Found a bug? [Open an issue](../../issues)
2. **Suggest Features**: Have an idea? Share it in discussions
3. **Submit Pull Requests**: 
   - Fork the repository
   - Create a feature branch
   - Make your changes
   - Test thoroughly
   - Submit a PR with clear description

### Development Setup

```bash
git clone <repository-url>
cd swiftui_aperture_extractor
swift build -c release
./build_app.sh
```

### Code Style
- Follow Swift API Design Guidelines
- Use meaningful variable names
- Add comments for complex logic
- Update README for new features

## Credits

This project was inspired by and draws database schema knowledge from:

**[osxphotos](https://github.com/RhetTbull/osxphotos)** by Rhet Turnbull  
The original Python-based tool for exporting photos from Apple Photos libraries. While Aperture Extractor is a complete rewrite in Swift with expanded format support, the database structure insights from osxphotos were invaluable.

### Implementation
- Native SwiftUI interface
- SQLite3 for database parsing
- AppKit for file operations
- Complete Swift rewrite (no Python dependencies)

## Roadmap

Potential future features:
- [ ] Smart Collections export
- [ ] Metadata preservation (EXIF, keywords, ratings)
- [ ] Duplicate detection
- [ ] Progress bar for large libraries
- [ ] Export selected albums/folders
- [ ] Video export improvements

## Support

For issues or questions:
1. Check this README
2. Search existing [Issues](../../issues)
3. Review log output for specific errors
4. Create a new issue with:
   - macOS version
   - Library type and size
   - Error messages from log
   - Steps to reproduce

## Version History

**1.0.0** -Initial Release (February 2026)
- Aperture 3 support
- Photos 4-8+ support
- iPhoto 9 support
- Lightroom Classic support (bundled only)
- Multi-library selection
- Flexible export destinations
- Recursive scanning
- Type filtering
- Native SwiftUI interface

---

**Note**: This tool extracts photos from libraries but does not modify source libraries. Your original libraries remain untouched.

Made with ❤️ for photographers migrating from legacy Apple photo apps
