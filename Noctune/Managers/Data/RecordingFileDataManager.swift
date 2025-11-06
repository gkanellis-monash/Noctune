//
//  RecordingFileDataManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 2/11/2025.
//

import Foundation

class RecordingFileManager {
    // MARK: - Singleton
    
    static let shared = RecordingFileManager()
    
    // MARK: - Properties
    
    private let fileManager = FileManager.default
    private let documentsDirectory: URL
    
    // MARK: - Initialization
    
    private init() {
        documentsDirectory = fileManager.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
    }
    
    // MARK: - Public Methods
    
    func urlForFile(named filename: String) -> URL {
        documentsDirectory.appendingPathComponent(filename)
    }
    
    /// Delete a recording file from disk
    /// - Parameter url: The URL of the file to delete
    /// - Returns: true if successful, false otherwise
    @discardableResult
    func deleteRecording(at url: URL) -> Bool {
        do {
            try fileManager.removeItem(at: url)
            print("🗑️ Deleted file: \(url.lastPathComponent)")
            return true
        } catch {
            print("⚠️ Failed to delete file: \(error.localizedDescription)")
            return false
        }
    }
    
    /// Get URL for saving a new recording
    /// - Parameters:
    ///   - title: Optional title for the recording
    ///   - pieceId: ID of the piece this recording belongs to
    /// - Returns: URL where the recording should be saved
    func urlForNewRecording(title: String? = nil, pieceId: UUID) -> URL {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        
        if let title = title, !title.isEmpty {
            // Sanitize title for filename
            let sanitizedTitle = title.replacingOccurrences(of: " ", with: "_")
                .replacingOccurrences(of: "/", with: "-")
            let filename = "\(sanitizedTitle)_\(pieceId).m4a"
            return documentsDirectory.appendingPathComponent(filename)
        } else {
            // Use timestamp as filename
            let filename = "recording_\(timestamp).m4a"
            return documentsDirectory.appendingPathComponent(filename)
        }
    }
    
    /// Check if recording file exists
    /// - Parameter url: The URL to check
    /// - Returns: true if file exists, false otherwise
    func recordingExists(at url: URL) -> Bool {
        fileManager.fileExists(atPath: url.path)
    }
    
    /// Get all recording files in documents directory
    /// - Returns: Array of URLs for all .m4a files
    func getAllRecordingFiles() -> [URL] {
        do {
            let files = try fileManager.contentsOfDirectory(
                at: documentsDirectory,
                includingPropertiesForKeys: nil
            )
            return files.filter { $0.pathExtension == "m4a" }
        } catch {
            print("⚠️ Failed to read documents directory: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Find and delete orphaned recording files
    /// (Files that don't belong to any piece)
    /// - Parameter validURLs: Set of URLs that should be kept
    /// - Returns: Number of orphaned files deleted
    @discardableResult
    func cleanupOrphanedFiles(validURLs: Set<URL>) -> Int {
        let allFiles = getAllRecordingFiles()
        var deletedCount = 0
        
        // Extract filenames from valid URLs for comparison
        let validFilenames = Set(validURLs.map { $0.lastPathComponent })
        
        for fileURL in allFiles {
            let filename = fileURL.lastPathComponent
            
            // Compare by filename only (handles container path changes)
            if !validFilenames.contains(filename) {
                print("🗑️ Deleting orphaned file: \(filename)")
                if deleteRecording(at: fileURL) {
                    deletedCount += 1
                }
            }
        }
        
        if deletedCount > 0 {
            print("🧹 Cleaned up \(deletedCount) orphaned recording file(s)")
        }
        
        return deletedCount
    }
    
    /// Get total size of all recordings
    /// - Returns: Total size in bytes
    func totalRecordingSize() -> Int64 {
        let files = getAllRecordingFiles()
        var totalSize: Int64 = 0
        
        for fileURL in files {
            if let attributes = try? fileManager.attributesOfItem(atPath: fileURL.path),
               let size = attributes[.size] as? Int64 {
                totalSize += size
            }
        }
        
        return totalSize
    }
    
    /// Format bytes to human-readable string
    /// - Parameter bytes: Size in bytes
    /// - Returns: Formatted string (e.g., "2.3 MB")
    func formatFileSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}
