import Foundation
import SQLite3

struct PhotoAsset {
    let uuid: String
    let filename: String
    let directory: String?
    let hasAdjustments: Bool
    let isPhoto: Bool
    let isMissing: Bool
    let isAperture: Bool
    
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
            // Try both .jpeg and .heic for edited photos
            let jpegPath = "\(libraryPath)/resources/renders/\(firstChar)/\(uuid)_1_201_a.jpeg"
            let heicPath = "\(libraryPath)/resources/renders/\(firstChar)/\(uuid)_1_201_a.heic"
            
            if FileManager.default.fileExists(atPath: jpegPath) {
                return jpegPath
            } else if FileManager.default.fileExists(atPath: heicPath) {
                return heicPath
            }
        } else {
            // Video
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
    private var isLightroom: Bool = false
    
    init(libraryURL: URL) throws {
        // Check if this is a Lightroom catalog (file, not bundle)
        var isDirectory: ObjCBool = false
        FileManager.default.fileExists(atPath: libraryURL.path, isDirectory: &isDirectory)
        
        if !isDirectory.boolValue && libraryURL.pathExtension.lowercased() == "lrcat" {
            // Lightroom Classic catalog
            self.libraryPath = libraryURL.deletingLastPathComponent().path
            self.mastersPath = self.libraryPath
            self.photosVersion = 99  // Special marker for Lightroom
            self.isLightroom = true
            
            let flags = SQLITE_OPEN_READONLY | SQLITE_OPEN_NOMUTEX
            if sqlite3_open_v2(libraryURL.path, &db, flags, nil) != SQLITE_OK {
                throw NSError(domain: "PhotosDatabase", code: 2,
                             userInfo: [NSLocalizedDescriptionKey: "Failed to open Lightroom catalog"])
            }
            return
        }
        
        // Bundle-based libraries (Photos, Aperture, iPhoto)
        self.libraryPath = libraryURL.path
        
        // Determine database path and version
        let photosSqlite = libraryURL.appendingPathComponent("database/Photos.sqlite")
        let photosDb = libraryURL.appendingPathComponent("database/photos.db")
        let apertureDb = libraryURL.appendingPathComponent("Database/apdb/Library.apdb")
        let iPhotoDb = libraryURL.appendingPathComponent("Database/apdb/Library.apdb")
        let iPhotoMainDb = libraryURL.appendingPathComponent("Database/iPhotoMain.db")
        
        let dbPath: String
        if FileManager.default.fileExists(atPath: apertureDb.path) {
            dbPath = apertureDb.path
            self.photosVersion = 3  // Aperture
            self.mastersPath = libraryURL.appendingPathComponent("Masters").path
        } else if FileManager.default.fileExists(atPath: iPhotoDb.path) {
            dbPath = iPhotoDb.path
            self.photosVersion = 6  // iPhoto using Aperture-style DB
            self.mastersPath = libraryURL.appendingPathComponent("Masters").path
        } else if FileManager.default.fileExists(atPath: iPhotoMainDb.path) {
            dbPath = iPhotoMainDb.path
            self.photosVersion = 7  // iPhoto with own DB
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
            var msg = "No supported database found at:\n"
            msg += "  Library: \(libraryURL.path)\n"
            msg += "  Tried:\n"
            msg += "    - \(apertureDb.path) [\(FileManager.default.fileExists(atPath: apertureDb.path) ? "EXISTS" : "NOT FOUND")]\n"
            msg += "    - \(iPhotoMainDb.path) [\(FileManager.default.fileExists(atPath: iPhotoMainDb.path) ? "EXISTS" : "NOT FOUND")]\n"
            msg += "    - \(photosSqlite.path) [\(FileManager.default.fileExists(atPath: photosSqlite.path) ? "EXISTS" : "NOT FOUND")]\n"
            msg += "    - \(photosDb.path) [\(FileManager.default.fileExists(atPath: photosDb.path) ? "EXISTS" : "NOT FOUND")]"
            throw NSError(domain: "PhotosDatabase", code: 1, 
                         userInfo: [NSLocalizedDescriptionKey: msg])
        }
        
        // Open database read-only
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
        if photosVersion == 99 {
            // Lightroom Classic catalog (bundled only)
            query = """
            SELECT 
                Adobe_images.id_global,
                AgLibraryFile.baseName || '.' || AgLibraryFile.extension,
                AgLibraryFolder.pathFromRoot,
                0,
                CASE WHEN AgLibraryFile.extension IN ('jpg', 'jpeg', 'png', 'heic', 'tiff', 'tif') THEN 0 ELSE 1 END,
                0
            FROM Adobe_images
            JOIN AgLibraryFile ON Adobe_images.rootFile = AgLibraryFile.id_local
            JOIN AgLibraryFolder ON AgLibraryFile.folder = AgLibraryFolder.id_local
            JOIN AgLibraryRootFolder ON AgLibraryFolder.rootFolder = AgLibraryRootFolder.id_local
            WHERE AgLibraryRootFolder.absolutePath NOT LIKE '/%'
            AND AgLibraryRootFolder.absolutePath NOT LIKE '[A-Z]:%'
            """
        } else if photosVersion == 3 || photosVersion == 6 {
            // Aperture or iPhoto (using Aperture-style DB structure)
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
            """
        } else if photosVersion == 7 {
            // iPhoto with its own database schema
            query = """
            SELECT 
                guid,
                name,
                relativePath,
                0,
                mediaType,
                0
            FROM RKVersion
            WHERE isInTrash = 0
            """
        } else if photosVersion >= 5 {
            // Photos 5+ (macOS 10.15+)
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
            """
        } else {
            // Photos 4 and earlier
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
                
                // kind: 0 = photo, 1 = video (Photos 5+)
                // type: IMAGE = photo, MOVIE = video (Photos 4, Aperture, iPhoto)
                let isPhoto = (photosVersion >= 5) ? (kind == 0) : (kind == 0 || kind == 1)
                
                let asset = PhotoAsset(
                    uuid: uuid,
                    filename: filename,
                    directory: directory,
                    hasAdjustments: hasAdjustments,
                    isPhoto: isPhoto,
                    isMissing: isMissing,
                    isAperture: photosVersion == 3 || photosVersion == 6
                )
                assets.append(asset)
            }
        }
        sqlite3_finalize(statement)
        
        return assets
    }
    
    func getMastersPath() -> String {
        return mastersPath
    }
    
    func getLibraryPath() -> String {
        return libraryPath
    }
}
