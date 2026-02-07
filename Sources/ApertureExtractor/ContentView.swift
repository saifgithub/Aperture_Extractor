import SwiftUI
import AppKit

enum LibraryType: String, CaseIterable, Identifiable {
    case aperture = "Aperture 3"
    case iPhoto = "iPhoto 9"
    case photos5 = "Photos 5-8+"
    case photos4 = "Photos 4"
    case lightroom = "Lightroom Classic"
    
    var id: String { rawValue }
    
    var extensions: [String] {
        switch self {
        case .aperture: return [".aplibrary"]
        case .iPhoto: return [".photolibrary", ".iphotolibrary", ".migratedphotolibrary"]
        case .photos5: return [".photoslibrary"]
        case .photos4: return [".photolibrary"]
        case .lightroom: return [".lrcat"]
        }
    }
    
    var icon: String {
        switch self {
        case .aperture: return "camera.aperture"
        case .iPhoto: return "photo.on.rectangle.angled"
        case .photos5, .photos4: return "photo.on.rectangle"
        case .lightroom: return "lr.circle.fill"
        }
    }
    
    var isBundle: Bool {
        switch self {
        case .lightroom: return false
        default: return true
        }
    }
}

enum ExportDestination: String, CaseIterable, Identifiable {
    case targetFolder = "Target Folder"
    case mainFolder = "Main Folder"
    case libraryFolder = "Library's Own Folder"
    
    var id: String { rawValue }
    
    var description: String {
        switch self {
        case .targetFolder: return "Extract to a folder you choose"
        case .mainFolder: return "Extract to the scanned directory"
        case .libraryFolder: return "Extract next to each library"
        }
    }

    var icon: String {
        switch self {
        case .targetFolder: return "folder.fill"
        case .mainFolder: return "folder"
        case .libraryFolder: return "externaldrive.fill"
        }
    }
}

struct ContentView: View {
    @State private var directoryURL: URL?
    @State private var libraries: [URL] = []
    @State private var selectedLibraries: Set<URL> = []
    @State private var enabledLibraryTypes: Set<LibraryType> = Set(LibraryType.allCases)
    @State private var isScanning = false
    @State private var log: String = ""
    @State private var exportDestination: ExportDestination = .targetFolder
    @State private var targetFolderURL: URL?

    private var libExtensions: [String] {
        enabledLibraryTypes.flatMap { $0.extensions }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header with gradient
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    Image(systemName: "photo.stack.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Aperture Extractor")
                            .font(.title)
                            .fontWeight(.bold)
                        Text("Extract photos from Aperture, Photos, iPhoto & Lightroom Classic")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [Color(nsColor: .controlBackgroundColor), Color.accentColor.opacity(0.05)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            
            Divider()
            
            VStack(alignment: .leading, spacing: 12) {
                // Directory Selection
                GroupBox {
                    HStack {
                        Image(systemName: "folder.fill")
                            .foregroundColor(.accentColor)
                        Text("Directory:")
                            .fontWeight(.medium)
                        Text(directoryURL?.path ?? "(no directory selected)")
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .foregroundColor(.secondary)
                        Spacer()
                        Button(action: { chooseDirectory() }) {
                            Label("Choose Directory", systemImage: "folder.badge.plus")
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    }
                }
                .padding(.horizontal)
                .padding(.top)

                // Library Types Filter
                GroupBox {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "line.3.horizontal.decrease.circle.fill")
                                .foregroundColor(.accentColor)
                            Text("Library Types")
                                .fontWeight(.semibold)
                        }
                        
                        HStack(spacing: 16) {
                            ForEach(LibraryType.allCases) { type in
                                Toggle(isOn: Binding(
                                    get: { enabledLibraryTypes.contains(type) },
                                    set: { enabled in
                                        if enabled {
                                            enabledLibraryTypes.insert(type)
                                        } else {
                                            enabledLibraryTypes.remove(type)
                                        }
                                        if directoryURL != nil {
                                            scanForLibraries()
                                        }
                                    }
                                )) {
                                    HStack(spacing: 4) {
                                        Image(systemName: type.icon)
                                        Text(type.rawValue)
                                            .font(.callout)
                                    }
                                }
                                .toggleStyle(.checkbox)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                Divider()

                HStack {
                    Text("Libraries Found: \(libraries.count)")
                        .fontWeight(.medium)
                    if !selectedLibraries.isEmpty {
                        Text("(\(selectedLibraries.count) selected)")
                            .foregroundColor(.accentColor)
                            .font(.subheadline)
                    }
                    Spacer()
                    Button("Refresh List") { scanForLibraries() }
                        .disabled(directoryURL == nil)
                }
                .padding(.horizontal)

                List(libraries, id: \.self, selection: $selectedLibraries) { url in
                    HStack {
                        let libType = getLibraryType(for: url)
                        Image(systemName: libType.icon)
                            .foregroundColor(.accentColor)
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 4) {
                                Text(url.lastPathComponent)
                                    .font(.system(.body, design: .default))
                                Text("(\(libType.rawValue))")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            if let baseDir = directoryURL?.path {
                                let relativePath = url.deletingLastPathComponent().path
                                    .replacingOccurrences(of: baseDir, with: "")
                                    .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                                
                                Text(relativePath.isEmpty ? "(root folder)" : "📁 \(relativePath)")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                            }
                        }
                        Spacer()
                    }
                    .padding(.vertical, 2)
                }
                .frame(minHeight: 200)

                Divider()
                
                // Export Destination (compact horizontal layout)
                GroupBox {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "arrow.down.doc.fill")
                                .foregroundColor(.accentColor)
                            Text("Export Destination")
                                .fontWeight(.semibold)
                        }

                        HStack(spacing: 12) {
                            ForEach(ExportDestination.allCases) { dest in
                                Button(action: { exportDestination = dest }) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(spacing: 6) {
                                            Image(systemName: dest.icon)
                                                .foregroundColor(.accentColor)
                                            Text(dest.rawValue)
                                                .font(.callout)
                                                .foregroundColor(.primary)
                                        }
                                        Text(dest.description)
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(exportDestination == dest ? Color.accentColor : Color.clear, lineWidth: 1)
                                    )
                                }
                                .buttonStyle(.borderless)
                            }
                        }

                        if exportDestination == .targetFolder {
                            HStack {
                                Image(systemName: "folder.fill")
                                    .foregroundColor(.orange)
                                Text("Target:")
                                    .fontWeight(.medium)
                                Text(targetFolderURL?.path ?? "(not selected)")
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Button(action: { chooseTargetFolder() }) {
                                    Label("Choose", systemImage: "folder.badge.gear")
                                }
                                .buttonStyle(.bordered)
                            }
                            .padding(.top, 4)
                        }
                    }
                }
                .padding(.horizontal)
                
                Divider()

                // Action Buttons
                HStack(spacing: 12) {
                    Button(action: { exportLibraries(Array(selectedLibraries)) }) {
                        Label(isScanning ? "Exporting..." : "Extract Selected", systemImage: "square.and.arrow.down.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(selectedLibraries.isEmpty || isScanning || !canExport())
                    
                    Button(action: { exportLibraries(libraries) }) {
                        Label("Extract All", systemImage: "square.and.arrow.down.on.square.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .controlSize(.large)
                    .disabled(libraries.isEmpty || isScanning || !canExport())
                    
                    Button(action: { log = "" }) {
                        Label("Clear Log", systemImage: "trash")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .disabled(log.isEmpty)

                    Spacer()
                    
                    if isScanning {
                        HStack(spacing: 6) {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Processing...")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
            }

            Divider()
            
            // Export Log
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "doc.text.fill")
                        .foregroundColor(.accentColor)
                    Text("Export Log")
                        .font(.headline)
                    Spacer()
                    if isScanning {
                        HStack(spacing: 6) {
                            ProgressView()
                                .scaleEffect(0.7)
                                .controlSize(.small)
                            Text("Processing...")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                ScrollViewReader { proxy in
                    ScrollView {
                        Text(log.isEmpty ? "💡 Ready to export. Select libraries and click 'Extract Selected' or 'Extract All'." : log)
                            .font(.system(.callout, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .foregroundColor(log.isEmpty ? .secondary : .primary)
                            .id("logText")
                    }
                    .background(Color(nsColor: .textBackgroundColor))
                    .cornerRadius(6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                    )
                    .padding(.horizontal)
                    .frame(minHeight: 150)
                    .onChange(of: log) { _ in
                        proxy.scrollTo("logText", anchor: .bottom)
                    }
                }
            }
        }
    }

    private func chooseDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "Choose"
        if panel.runModal() == .OK, let url = panel.url {
            directoryURL = url
            scanForLibraries()
        }
    }
    
    private func chooseTargetFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "Choose Export Folder"
        panel.message = "Select where to create extracted library folders"
        if panel.runModal() == .OK, let url = panel.url {
            targetFolderURL = url
        }
    }
    
    private func canExport() -> Bool {
        switch exportDestination {
        case .targetFolder:
            return targetFolderURL != nil
        case .mainFolder:
            return directoryURL != nil
        case .libraryFolder:
            return true
        }
    }

    private func scanForLibraries() {
        guard let dir = directoryURL else { return }
        guard !enabledLibraryTypes.isEmpty else {
            log.append("⚠️ No library types selected!\n")
            return
        }
        
        isScanning = true
        libraries = []
        selectedLibraries = []
        
        let typeNames = enabledLibraryTypes.map { $0.rawValue }.sorted().joined(separator: ", ")
        log.append("Scanning \(dir.path) for: \(typeNames)\n")
        log.append("(including subfolders)\n")

        DispatchQueue.global(qos: .userInitiated).async {
            var found: [URL] = []
            self.scanDirectory(dir, foundLibraries: &found)

            DispatchQueue.main.async {
                self.libraries = found.sorted(by: { $0.path < $1.path })
                self.isScanning = false
                if found.isEmpty {
                    self.log.append("⚠️ No libraries found!\n")
                } else {
                    self.log.append("Found \(self.libraries.count) libraries:\n")
                    for lib in self.libraries {
                        let relativePath = lib.deletingLastPathComponent().path
                            .replacingOccurrences(of: dir.path, with: "")
                            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                        let pathInfo = relativePath.isEmpty ? "(root)" : "(\(relativePath))"
                        
                        // Determine library type
                        let libType = self.getLibraryType(for: lib)
                        let typeIcon = libType == .aperture ? "📷" : "🖼️"
                        
                        self.log.append("  \(typeIcon) \(lib.lastPathComponent) \(pathInfo)\n")
                    }
                }
            }
        }
    }
    
    private func getLibraryType(for url: URL) -> LibraryType {
        let lower = url.lastPathComponent.lowercased()
        for type in LibraryType.allCases {
            if type.extensions.contains(where: { lower.hasSuffix($0) }) {
                return type
            }
        }
        return .photos5 // default
    }
    
    private func scanDirectory(_ dir: URL, foundLibraries: inout [URL]) {
        guard let contents = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.isDirectoryKey, .isRegularFileKey]) else { return }
        
        for url in contents {
            var isDir: ObjCBool = false
            FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir)
            
            let lower = url.lastPathComponent.lowercased()
            
            // Check if this matches any enabled library type
            var matched = false
            for type in enabledLibraryTypes {
                if type.extensions.contains(where: { lower.hasSuffix($0) }) {
                    // For bundle types, must be a directory
                    // For file types (Lightroom), must be a file
                    if type.isBundle && isDir.boolValue {
                        foundLibraries.append(url)
                        matched = true
                        break
                    } else if !type.isBundle && !isDir.boolValue {
                        foundLibraries.append(url)
                        matched = true
                        break
                    }
                }
            }
            
            // If it's a directory and we didn't match it as a library, scan it recursively
            if !matched && isDir.boolValue {
                scanDirectory(url, foundLibraries: &foundLibraries)
            }
        }
    }

    private func exportLibraries(_ librariesToExport: [URL]) {
        guard !librariesToExport.isEmpty else { return }
        
        isScanning = true
        log.append("Starting export of \(librariesToExport.count) libraries...\n")
        log.append("Export mode: \(exportDestination.rawValue)\n")

        DispatchQueue.global(qos: .userInitiated).async {
            for lib in librariesToExport {
                autoreleasepool {
                    self.exportLibrary(lib)
                }
            }

            DispatchQueue.main.async {
                self.log.append("✓ All \(librariesToExport.count) libraries processed.\n")
                self.isScanning = false
            }
        }
    }
    
    private func getExportDirectory(for libraryURL: URL) -> URL? {
        switch exportDestination {
        case .targetFolder:
            return targetFolderURL
        case .mainFolder:
            return directoryURL
        case .libraryFolder:
            return libraryURL.deletingLastPathComponent()
        }
    }
    
    private func getUniqueOutputPath(baseDir: URL, libraryURL: URL, libraryName: String) -> URL {
        var outputName = libraryName
        var counter = 1
        var outputPath = baseDir.appendingPathComponent(outputName)
        
        // Check for duplicates and add counter if needed
        while FileManager.default.fileExists(atPath: outputPath.path) {
            // If it's the same library path, it's not a duplicate
            if outputPath.path == libraryURL.path {
                break
            }
            outputName = "\(libraryName)_\(counter)"
            outputPath = baseDir.appendingPathComponent(outputName)
            counter += 1
        }
        
        return outputPath
    }

    private func exportLibrary(_ libraryURL: URL) {
        let base = libraryURL.lastPathComponent
        let name = (base as NSString).deletingPathExtension
        
        guard let exportDir = getExportDirectory(for: libraryURL) else {
            DispatchQueue.main.async {
                self.log.append("\n❌ Export directory not set!\n")
            }
            return
        }
        
        DispatchQueue.main.async {
            self.log.append("\n📚 Processing: \(base)\n")
        }
        
        // Open database
        let photosDB: PhotosDatabase
        do {
            photosDB = try PhotosDatabase(libraryURL: libraryURL)
        } catch {
            DispatchQueue.main.async {
                self.log.append("  ❌ Failed to open database:\n")
                self.log.append("     \(error.localizedDescription)\n")
                // Also check if it's actually a directory
                var isDir: ObjCBool = false
                if !FileManager.default.fileExists(atPath: libraryURL.path, isDirectory: &isDir) {
                    self.log.append("     Library does not exist!\n")
                } else if !isDir.boolValue {
                    self.log.append("     Path is not a directory!\n")
                }
            }
            return
        }
        
        // Fetch all assets
        let assets = photosDB.fetchAssets()
        DispatchQueue.main.async {
            self.log.append("  Found \(assets.count) assets in database\n")
        }
        
        // Create output folder with unique name
        let outDir = getUniqueOutputPath(baseDir: exportDir, libraryURL: libraryURL, libraryName: name)
        
        DispatchQueue.main.async {
            self.log.append("  Export to: \(outDir.path)\n")
        }
        
        do {
            try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
        } catch {
            DispatchQueue.main.async {
                self.log.append("  ❌ Failed to create output folder: \(error.localizedDescription)\n")
            }
            return
        }
        
        var exportedCount = 0
        var skippedCount = 0
        let libraryPath = photosDB.getLibraryPath()
        let mastersPath = photosDB.getMastersPath()
        
        for (index, asset) in assets.enumerated() {
            // Progress update every 100 items
            if index % 100 == 0 {
                DispatchQueue.main.async {
                    self.log.append("  Progress: \(index)/\(assets.count)...\n")
                }
            }
            
            // Export edited version if available, otherwise original
            if asset.hasAdjustments, let editedPath = asset.editedPath(libraryPath: libraryPath) {
                let destFilename = (asset.filename as NSString).deletingPathExtension + "_edited." + (editedPath as NSString).pathExtension
                let dest = outDir.appendingPathComponent(destFilename)
                
                if !FileManager.default.fileExists(atPath: dest.path) {
                    do {
                        try FileManager.default.copyItem(atPath: editedPath, toPath: dest.path)
                        exportedCount += 1
                    } catch {
                        // Silently skip errors to avoid log spam
                        skippedCount += 1
                    }
                }
            } else if let originalPath = asset.originalPath(libraryPath: libraryPath, mastersPath: mastersPath) {
                let dest = outDir.appendingPathComponent(asset.filename)
                
                if !FileManager.default.fileExists(atPath: dest.path) {
                    do {
                        try FileManager.default.copyItem(atPath: originalPath, toPath: dest.path)
                        exportedCount += 1
                        
                        // Check for live photo companion video
                        if asset.isPhoto {
                            let livePhotoPath = (originalPath as NSString).deletingPathExtension + ".mov"
                            if FileManager.default.fileExists(atPath: livePhotoPath) {
                                let liveDest = (dest.path as NSString).deletingPathExtension + ".mov"
                                if !FileManager.default.fileExists(atPath: liveDest) {
                                    try? FileManager.default.copyItem(atPath: livePhotoPath, toPath: liveDest)
                                }
                            }
                        }
                    } catch {
                        skippedCount += 1
                    }
                }
            } else {
                skippedCount += 1
            }
        }
        
        DispatchQueue.main.async {
            self.log.append("  ✓ Exported \(exportedCount) files (\(skippedCount) skipped/missing)\n")
            self.log.append("  → \(outDir.path)\n")
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View { ContentView() }
}
