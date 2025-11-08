//
//  MusicPieceDataManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.

import SwiftUI

class MusicPieceDataManager: ObservableObject, DataManager {
    typealias Item = MusicPiece
    
    // MARK: - Singleton
    
    static let shared = MusicPieceDataManager()
    
    // MARK: - Published Properties
    
    @Published var items: [MusicPiece] = []
    
    // MARK: - DataManager Protocol
    
    let storageKey = "SavedMusicPieces"
    
    // MARK: - Initialization
    
    private init() {
        load()
    }
    
    // MARK: - Public Methods
    
    /// Add a piece if it doesn't already exist
    func add(_ piece: MusicPiece) -> Bool {
        // Build set of existing duplicate check keys
        let existingKeys = Set(items.map { $0.duplicateCheckKey() })
        
        // Use SaveableItem protocol to check if piece can be saved
        guard piece.canSave(checkingAgainst: existingKeys) else {
            print("⚠️ Piece already exists: \(piece.title)")
            return false
        }
        
        items.append(piece)
        save()
        print("✅ \(piece.saveSuccessMessage)")
        return true
    }
    
    /// Delete a piece and all its recordings
    func delete(_ piece: MusicPiece) {
        // Delete all associated recording files using RecordingFileManager
        for recording in piece.recordings {
            RecordingFileManager.shared.deleteRecording(at: recording.fileURL)
        }
        
        items.removeAll { $0.id == piece.id }
        save()
        print("🗑️ Deleted piece: \(piece.title) with \(piece.recordings.count) recording(s)")
    }
    
    /// Delete all pieces for a specific instrument (cascade deletion)
    @discardableResult
    func deleteAllPieces(for instrumentId: UUID) -> Int {
        let piecesToDelete = items.filter { $0.instrumentId == instrumentId }
        let count = piecesToDelete.count
        
        // Delete each piece (which will delete its recordings)
        for piece in piecesToDelete {
            delete(piece)
        }
        
        print("🗑️ Cascade deleted \(count) piece(s) for instrument")
        return count
    }
    
    /// Get all pieces for a specific instrument
    func getPieces(for instrumentId: UUID) -> [MusicPiece] {
        items.filter { $0.instrumentId == instrumentId }
    }
    
    /// Add a recording to a specific piece
    func addRecording(_ recording: Recording, to piece: MusicPiece) -> Bool {
        guard let index = items.firstIndex(where: { $0.id == piece.id }) else {
            print("❌ Piece not found: \(piece.title)")
            return false
        }
        
        items[index].recordings.append(recording)
        save()
        
        print("✅ Recording added to piece: \(piece.title)")
        print("   Total recordings: \(items[index].recordings.count)")
        return true
    }
    
    /// Delete a recording from a piece
    func deleteRecording(_ recording: Recording, from piece: MusicPiece) -> Bool {
        guard let index = items.firstIndex(where: { $0.id == piece.id }) else {
            print("❌ Piece not found")
            return false
        }
        
        // Remove from array
        items[index].recordings.removeAll { $0.id == recording.id }
        
        // Delete file using RecordingFileManager
        RecordingFileManager.shared.deleteRecording(at: recording.fileURL)
        
        save()
        print("🗑️ Recording deleted from piece: \(piece.title)")
        return true
    }
    
    /// Create piece from API data
    func addAPIPiece(_ apiPiece: APIPiece, to instrumentId: UUID) async -> Bool {
        // Fetch composer details from API
        var composerEpoch: String?
        var composerBirth: String?
        var composerDeath: String?
        
        do {
            let composers = try await OpenOpusService.shared.searchComposer(name: apiPiece.composerName)
            if let composer = composers.first {
                composerEpoch = composer.epoch
                composerBirth = composer.birth
                composerDeath = composer.death
            }
        } catch {
            print("⚠️ Could not fetch composer details: \(error)")
        }
        
        let newPiece = MusicPiece(
            title: apiPiece.title,
            composer: apiPiece.composerName,
            instrumentId: instrumentId,
            isCustom: false,
            genre: apiPiece.genre,
            subtitle: apiPiece.subtitle,
            isPopular: apiPiece.popular == "1",
            isRecommended: apiPiece.recommended == "1",
            composerEpoch: composerEpoch,
            composerBirth: composerBirth,
            composerDeath: composerDeath
        )
        
        return add(newPiece)
    }
    
    /// Get all valid recording URLs (for orphan cleanup)
    func getAllValidRecordingURLs() -> Set<URL> {
        var urls = Set<URL>()
        for piece in items {
            for recording in piece.recordings {
                // fileURL computed dynamically with current path
                urls.insert(recording.fileURL)
            }
        }
        return urls
    }
    /// Debug method: Show all recordings across all pieces
    func debugAllRecordings() {
        print("\n🔍 DEBUG: All recordings in database:")
        print(String(repeating: "=", count: 60))  // ✅ FIXED
        
        var totalRecordings = 0
        
        for piece in items {
            if !piece.recordings.isEmpty {
                print("\n📝 Piece: \(piece.title)")
                print("   Composer: \(piece.composer)")
                print("   Recordings: \(piece.recordings.count)")
                
                for (index, recording) in piece.recordings.enumerated() {
                    let exists = RecordingFileManager.shared.recordingExists(at: recording.fileURL)
                    let status = exists ? "✅ EXISTS" : "❌ MISSING"
                    print("   \(index + 1). \(status) - \(recording.title)")
                    print("      File: \(recording.fileURL.lastPathComponent)")
                }
                
                totalRecordings += piece.recordings.count
            }
        }
        
        print("\n" + String(repeating: "=", count: 60))  // ✅ FIXED
        print("📊 Total recordings in database: \(totalRecordings)")
        print(String(repeating: "=", count: 60) + "\n")  // ✅ FIXED
    }
}

// MARK: - Computed Properties (Backward Compatibility)

extension MusicPieceDataManager {
    /// Convenience accessor for pieces (matches old API)
    var pieces: [MusicPiece] {
        get { items }
        set { items = newValue }
    }
    
    /// Convenience method (matches old API)
    func deletePiece(_ piece: MusicPiece) {
        delete(piece)
    }
    
    /// Convenience method (matches old API)
    func addPiece(_ piece: MusicPiece) -> Bool {
        add(piece)
    }

    // MARK: - Debug Methods
    
    /// Debug method: Show all pieces in database
    func debugAllPieces() {
        print("\n🔍 DEBUG: All pieces in database:")
        print(String(repeating: "=", count: 60))
        
        if items.isEmpty {
            print("   (No pieces found)")
        } else {
            for (index, piece) in items.enumerated() {
                print("\n\(index + 1). \(piece.title)")
                print("   Composer: \(piece.composer)")
                print("   Instrument ID: \(piece.instrumentId)")
                print("   Custom: \(piece.isCustom ? "Yes" : "No")")
                print("   Recordings: \(piece.recordings.count)")
                print("   Date created: \(piece.dateCreated.formatted(date: .abbreviated, time: .shortened))")
            }
        }
        
        print("\n" + String(repeating: "=", count: 60))
        print("📊 Total pieces: \(items.count)")
        print(String(repeating: "=", count: 60) + "\n")
    }
    
    // MARK: - Cleanup Methods
    /// Remove pieces that belong to deleted instruments
    func removePiecesForDeletedInstruments() {
        print("\n🧹 Checking for pieces belonging to deleted instruments...")
        
        // Get all valid instrument IDs
        let validInstrumentIds = Set(InstrumentDataManager.shared.items.map { $0.id })
        
        // Find pieces with invalid instrument IDs
        let orphanedPieces = items.filter { !validInstrumentIds.contains($0.instrumentId) }
        
        if orphanedPieces.isEmpty {
            print("   ✅ All pieces belong to existing instruments\n")
            return
        }
        
        print("   ⚠️ Found \(orphanedPieces.count) piece(s) for deleted instruments:")
        
        // Remove orphaned pieces
        for piece in orphanedPieces {
            print("   🗑️ Removing: \(piece.title) (instrument no longer exists)")
            delete(piece)  // Uses existing delete method (cleans up recordings too)
        }
        
        print("✅ Removed \(orphanedPieces.count) orphaned piece(s)\n")
    }

    /// Remove recordings from database that have missing files
    func removeRecordingsWithMissingFiles() {
        print("\n🧹 Cleaning up database entries for missing files...")
        var totalRemoved = 0
        
        for index in items.indices {
            let beforeCount = items[index].recordings.count
            
            // Keep only recordings whose files actually exist
            let validRecordings = items[index].recordings.filter { recording in
                let exists = RecordingFileManager.shared.recordingExists(at: recording.fileURL)
                if !exists {
                    print("   ⚠️ Removing: \(recording.title) from \(items[index].title)")
                    print("      Missing file: \(recording.fileURL.lastPathComponent)")
                }
                return exists
            }
            
            let removedCount = beforeCount - validRecordings.count
            totalRemoved += removedCount
            
            if removedCount > 0 {
                items[index].recordings = validRecordings
                print("   🗑️ Removed \(removedCount) recording(s) from \(items[index].title)")
            }
        }
        
        if totalRemoved > 0 {
            save()
            print("\n✅ Database cleanup complete: Removed \(totalRemoved) entries for missing files\n")
        } else {
            print("\n✅ Database cleanup complete: All recording files exist\n")
        }
    }

    /// Remove duplicate pieces (same title + composer + instrument)
    func removeDuplicatePieces() {
        print("\n🔍 Checking for duplicate pieces...")
        
        var seenKeys = Set<String>()
        var duplicates: [MusicPiece] = []
        
        for piece in items {
            let key = piece.duplicateCheckKey()
            
            if seenKeys.contains(key) {
                duplicates.append(piece)
                print("   ⚠️ Found duplicate: \(piece.title) by \(piece.composer)")
            } else {
                seenKeys.insert(key)
            }
        }
        
        if duplicates.isEmpty {
            print("   ✅ No duplicates found\n")
            return
        }
        
        // Remove duplicates
        for duplicate in duplicates {
            items.removeAll { $0.id == duplicate.id }
            print("   🗑️ Removed duplicate: \(duplicate.title)")
        }
        
        save()
        print("✅ Removed \(duplicates.count) duplicate piece(s)\n")
    }
    
    func pieces(for instrumentId: UUID) -> [MusicPiece] {
        return items.filter { $0.instrumentId == instrumentId }
    }

}
