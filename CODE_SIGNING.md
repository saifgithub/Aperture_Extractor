# Code Signing & Notarization (Documentation)

This document outlines recommended steps for signing and notarizing the macOS app. Actual signing requires an Apple Developer account.

1) Create a Developer ID Application certificate in Apple Developer portal. Use your Apple ID (for example: saifulsaid@me.com) when prompted for account identity.
2) On your macOS build machine (with Xcode installed), sign the app:

   codesign --deep --force --options runtime -s "Developer ID Application: Your Name (TEAMID)" "Aperture Extractor.app"

3) Create a signed, flattened DMG (example uses `hdiutil` and `productsign`):

   # build and create dmg
   ./build_app.sh
   ./create_dmg.sh

   # sign the dmg
   productsign --sign "Developer ID Application: Your Name (TEAMID)" "Aperture-Extractor-1.0.dmg" "Aperture-Extractor-1.0-signed.dmg"

4) Notarize with Apple (requires API key or username/password):

   xcrun altool --notarize-app -f "Aperture-Extractor-1.0-signed.dmg" --primary-bundle-id com.aperture-extractor.apertureextractor -u <APPLE_ID> -p <APP_SPECIFIC_PASSWORD>

   # Poll notarization status and, once approved, staple the ticket
   xcrun stapler staple "Aperture-Extractor-1.0-signed.dmg"

Note: Notarization steps may require app-specific passwords or App Store Connect API keys and network access.
