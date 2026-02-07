# Release Draft - v1.0.0

Title: Aperture Extractor 1.0.0

Description:
Aperture Extractor is a native macOS app to extract photos from legacy libraries (Aperture, Photos, iPhoto, Lightroom Classic bundled catalogs). This release includes support for multi-library extraction, recursive scanning, and flexible export destinations.

Highlights:
- Native SwiftUI macOS app
- Supports Aperture 3, Photos 4-8+, iPhoto 9, Lightroom Classic (bundled)
- Multi-library selection and batch export
- DMG installer included

Assets to attach:
- `Aperture-Extractor-1.0.dmg` (created by `create_dmg.sh`)

Release notes:
- Initial public release.

Installation instructions:
1. Download the DMG from Releases
2. Open the DMG and drag `Aperture Extractor.app` to your Applications folder
3. Launch the app

Known issues:
- Lightroom: only bundled catalogs supported
- Metadata preservation limited in v1.0

Security & Privacy:
- The app performs local, read-only access to photo libraries and does not send data over the network.
