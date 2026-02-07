#!/usr/bin/swift

import Foundation
import SQLite3

// Include the PhotosDatabase code inline for testing
struct PhotoAsset {
    let uuid: String
    let filename: String
    let directory: String?
    let hasAdjustments: Bool
    let isPhoto: Bool
    let isMissing: Bool
    let isAperture: Bool  // Track if this is from Aperture
    
    func originalPath(libraryPath: String, mastersPath: String) -> String? {
        guard !isMissing else { return nil }
        guard let dir = directory else { return nil }
        
        if dir.hasPrefix("/") {
            return "\(dir)/\(filename)"
        } else {
            // In Aperture, imagePath includes the filename already
            if isAperture {
                return "\(mastersPath)/\(dir)"
            } else {
                // In Photos, directory is just the path
                return "\(mastersPath)/\(dir)/\(filename)"
            }
        }
    }
    
    func editedPath(libraryPath: String) -> String? {
        guard hasAdjustments else { return nil }
        let firstChar = String(uuid.prefix(1))
        
        if isPhoto {
            let jpegPath = "\(libraryPath)/resources/renders/\(firstChar)/\(uuid)_1_201_a.jpeg"
            let heicPath = "\(libraryPath)/resources/renders/\(firstChar)/\(uuid)_1_201_a.heic"
            
            if FileManager.default.fileExists(atPath: jpegPath) {
                return jpegPath
            } else if FileManager.default.fileExists(atPath: heicPath) {
                return heicPath
            }
        } else {
            let movPath = "\(libraryPath)/resources/renders/\(firstChar)/\(uuid)_2_0_a.mov"
            if FileManager.default.fileExists(atPath: movPath) {
                return movPath
            }
        }
        
        return nil
    }
}

class PhotosDatabase {
    private var db: OpaquePointer?
    private let libraryPath: String
    private let mastersPath: String
    private var photosVersion: Int = 5
    
    init(libraryURL: URL) throws {
        self.libraryPath = libraryURL.path
        
        let photosSqlite = libraryURL.appendingPathComponent("database/Photos.sqlite")
        let photosDb = libraryURL.appendingPathComponent("database/photos.db")
        let apertureDb = libraryURL.appendingPathComponent("Database/apdb/Library.apdb")
        
        let dbPath: String
        if FileManager.default.fileExists(atPath: apertureDb.path) {
            dbPath = apertureDb.path
            self.photosVersion = 3 // Aperture
            self.mastersPath = libraryURL.appendingPathComponent("Masters").path
        } else if FileManager.default.fileExists(atPath: photosSqlite.path) {
            dbPath = photosSqlite.path
            self.photosVersion = 5
            self.mastersPath = libraryURL.appendingPathComponent("originals").path
        } else if FileManager.default.fileExists(atPath: photosDb.path) {
            dbPath = photosDb.path
            self.photosVersion = 4
            self.mastersPath = libraryURL.appendingPathComponent("Masters").path
        } else {
            throw NSError(domain: "PhotosDatabase", code: 1, 
                         userInfo: [NSLocalizedDescriptionKey: "No Photos/Aperture database found"])
        }
        
        print("📂 Database: \(dbPath)")
        print("📁 Masters: \(mastersPath)")
        
        let flags = SQLITE_OPEN_READONLY | SQLITE_OPEN_NOMUTEX
        if sqlite3_open_v2(dbPath, &db, flags, nil) != SQLITE_OK {
            throw NSError(domain: "PhotosDatabase", code: 2,
                         userInfo: [NSLocalizedDescriptionKey: "Failed to open database"])
        }
    }
    
    deinit {
        if let db = db {
            sqlite3_close(db)
        }
    }
    
    func fetchAssets() -> [PhotoAsset] {
        guard let db = db else { return [] }
        
        var assets: [PhotoAsset] = []
        
        let query: String
        if photosVersion == 3 {
            // Aperture database
            query = """
            SELECT 
                RKVersion.uuid,
                COALESCE(RKMaster.originalFileName, RKMaster.fileName, RKMaster.name),
                RKMaster.imagePath,
                RKVersion.hasAdjustments,
                RKMaster.type,
                RKMaster.isMissing
            FROM RKVersion
            JOIN RKMaster ON RKVersion.masterUuid = RKMaster.uuid
            WHERE RKVersion.isInTrash = 0
            LIMIT 1000
            """
        } else if photosVersion >= 5 {
            query = """
            SELECT 
                ZASSET.ZUUID,
                ZASSET.ZFILENAME,
                ZASSET.ZDIRECTORY,
                ZASSET.ZHASADJUSTMENTS,
                ZASSET.ZKIND,
                COALESCE(ZASSET.ZTRASHEDSTATE, 0)
            FROM ZASSET
            WHERE COALESCE(ZASSET.ZTRASHEDSTATE, 0) = 0
            AND COALESCE(ZASSET.ZHIDDEN, 0) = 0
            LIMIT 1000
            """
        } else {
            query = """
            SELECT 
                RKVersion.uuid,
                RKMaster.originalFilename,
                RKMaster.imagePath,
                RKVersion.hasAdjustments,
                RKMaster.type,
                0
            FROM RKVersion
            JOIN RKMaster ON RKVersion.masterId = RKMaster.modelId
            WHERE RKVersion.isInTrash = 0
            LIMIT 1000
            """
        }
        
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            while sqlite3_step(statement) == SQLITE_ROW {
                let uuid = String(cString: sqlite3_column_text(statement, 0))
                
                let filename: String
                if let filenamePtr = sqlite3_column_text(statement, 1) {
                    filename = String(cString: filenamePtr)
                } else {
                    filename = "\(uuid).jpg"
                }
                
                let directory: String?
                if let dirPtr = sqlite3_column_text(statement, 2) {
                    directory = String(cString: dirPtr)
                } else {
                    directory = nil
                }
                
                let hasAdjustments = sqlite3_column_int(statement, 3) != 0
                let kind = sqlite3_column_int(statement, 4)
                let isMissing = sqlite3_column_int(statement, 5) != 0
                
                let isPhoto = (kind == 0 || kind == 1 || kind == 2)
                
                let asset = PhotoAsset(
                    uuid: uuid,
                    filename: filename,
                    directory: directory,
                    hasAdjustments: hasAdjustments,
                    isPhoto: isPhoto,
                    isMissing: isMissing,
                    isAperture: photosVersion == 3
                )
                assets.append(asset)
            }
        } else {
            let errMsg = String(cString: sqlite3_errmsg(db))
            print("❌ SQL Error: \(errMsg)")
        }
        sqlite3_finalize(statement)
        
        return assets
    }
    
    func getMastersPath() -> String { mastersPath }
    func getLibraryPath() -> String { libraryPath }
}

// Test script
print("🧪 Testing Aperture Extractor on Aperture Library")
print("=" + String(repeating: "=", count: 60))
print("")

let libraryPath = "/Volumes/SED8TB/Photo Lib/Aperture_extractor/sample/Early photos of amalina.aplibrary"
let libraryURL = URL(fileURLWithPath: libraryPath)

guard FileManager.default.fileExists(atPath: libraryPath) else {
    print("❌ Library not found at: \(libraryPath)")
    exit(1)
}

print("📚 Library: \(libraryURL.lastPathComponent)")
print("")

do {
    let db = try PhotosDatabase(libraryURL: libraryURL)
    print("✅ Database opened successfully")
    print("")
    
    let assets = db.fetchAssets()
    print("📊 Found \(assets.count) assets")
    print("")
    
    if assets.count > 0 {
        print("Sample assets:")
        for (i, asset) in assets.prefix(10).enumerated() {
            print("  \(i+1). \(asset.filename)")
            if let dir = asset.directory {
                print("     Path: \(dir)")
            }
            print("     UUID: \(asset.uuid)")
            print("     Type: \(asset.isPhoto ? "Photo" : "Video")")
            print("     Edited: \(asset.hasAdjustments ? "Yes" : "No")")
            print("")
        }
        
        // Test export
        let outputDir = URL(fileURLWithPath: "/Volumes/SED8TB/Photo Lib/Aperture_extractor/sample/Early_photos_export_test")
        try? FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)
        
        print("🚀 Testing export to: \(outputDir.path)")
        print("")
        
        var exportedCount = 0
        var errorCount = 0
        
        for asset in assets.prefix(10) {
            if let originalPath = asset.originalPath(libraryPath: db.getLibraryPath(), mastersPath: db.getMastersPath()) {
                let dest = outputDir.appendingPathComponent(asset.filename)
                
                if FileManager.default.fileExists(atPath: originalPath) {
                    do {
                        if !FileManager.default.fileExists(atPath: dest.path) {
                            try FileManager.default.copyItem(atPath: originalPath, toPath: dest.path)
                            exportedCount += 1
                            print("  ✓ \(asset.filename)")
                        } else {
                            print("  - \(asset.filename) (already exists)")
                        }
                    } catch {
                        errorCount += 1
                        print("  ✗ \(asset.filename): \(error.localizedDescription)")
                    }
                } else {
                    errorCount += 1
                    print("  ✗ \(asset.filename) (source missing at: \(originalPath))")
                }
            }
        }
        
        print("")
        print("=" + String(repeating: "=", count: 60))
        print("✅ Export test complete!")
        print("   Exported: \(exportedCount)")
        print("   Errors: \(errorCount)")
        print("   Output: \(outputDir.path)")
    }
    
} catch {
    print("❌ Error: \(error)")
    exit(1)
}
