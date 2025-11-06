//
//  DataCleanupUtility.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import Foundation

class DataCleanupUtility {
    
    /// Preview what files would be deleted without actually deleting them
    static func previewOrphanedRecordings() {
        print("🔍 PREVIEW MODE: Checking for orphaned files...")
        
        MusicPieceDataManager.shared.debugAllPieces()
        MusicPieceDataManager.shared.debugAllRecordings()

        
        let allFiles = RecordingFileManager.shared.getAllRecordingFiles()
        let validURLs = MusicPieceDataManager.shared.getAllValidRecordingURLs()
        let validPaths = Set(validURLs.map { $0.standardizedFileURL.path })
        
        print("📊 Total files on disk: \(allFiles.count)")
        print("📊 Valid recordings in database: \(validURLs.count)")
        
        var orphanedFiles: [URL] = []
        
        for fileURL in allFiles {
            let filePath = fileURL.standardizedFileURL.path
            if !validPaths.contains(filePath) {
                orphanedFiles.append(fileURL)
            }
        }
        
        if orphanedFiles.isEmpty {
            print("✅ No orphaned files found")
        } else {
            print("⚠️ Found \(orphanedFiles.count) orphaned file(s):")
            for fileURL in orphanedFiles {
                print("   🗑️ Would delete: \(fileURL.lastPathComponent)")
            }
        }
    }
    
    /// Clean up all orphaned recording files
    /// - Parameter dryRun: If true, only preview without deleting
    static func cleanupOrphanedRecordings(dryRun: Bool = false) {
        if dryRun {
            previewOrphanedRecordings()
            return
        }
        
        print("🧹 Starting cleanup process...")
        
        // Remove database entries for files that don't exist
        MusicPieceDataManager.shared.removeRecordingsWithMissingFiles()
        MusicPieceDataManager.shared.removeDuplicatePieces()
        MusicPieceDataManager.shared.removePiecesForDeletedInstruments()

        
        // Get updated list of valid recordings (after database cleanup)
        let validURLs = MusicPieceDataManager.shared.getAllValidRecordingURLs()
        print("📊 Found \(validURLs.count) valid recording(s) in database")
        
        // Delete orphaned files from disk
        let deletedCount = RecordingFileManager.shared.cleanupOrphanedFiles(validURLs: validURLs)
        
        if deletedCount > 0 {
            print("✅ Cleanup complete: Removed \(deletedCount) orphaned file(s)")
        } else {
            print("✅ Cleanup complete: No orphaned files found")
        }
    }
    
    /// Get statistics about current storage usage
    static func getStorageStats() {
        let allFiles = RecordingFileManager.shared.getAllRecordingFiles()
        let validURLs = MusicPieceDataManager.shared.getAllValidRecordingURLs()
        let validPaths = Set(validURLs.map { $0.standardizedFileURL.path })
        
        // Count orphans by comparing paths
        var orphanedCount = 0
        for fileURL in allFiles {
            let filePath = fileURL.standardizedFileURL.path
            if !validPaths.contains(filePath) {
                orphanedCount += 1
            }
        }
        
        let totalSize = RecordingFileManager.shared.totalRecordingSize()
        
        print("📊 Storage Statistics:")
        print("   Total files: \(allFiles.count)")
        print("   Valid recordings: \(validURLs.count)")
        print("   Orphaned files: \(orphanedCount)")
        print("   Total size: \(RecordingFileManager.shared.formatFileSize(totalSize))")
    }
}
