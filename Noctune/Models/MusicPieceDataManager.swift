//
//  MusicPieceDataManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import SwiftUI

class MusicPieceDataManager: ObservableObject {
    static let shared = MusicPieceDataManager()
    
    @Published var pieces: [MusicPiece] = []
    
    private let userDefaultsKey = "SavedMusicPieces"
    
    init() {
        loadPieces()
    }
    
    func addPiece(_ piece: MusicPiece) {
        pieces.append(piece)
        savePieces()
    }
    
    func deletePiece(_ piece: MusicPiece) {
        pieces.removeAll { $0.id == piece.id }
        savePieces()
    }
    
    func getPieces(for instrumentId: UUID) -> [MusicPiece] {
        return pieces.filter { $0.instrumentId == instrumentId }
    }
    
    // Move this function to your view, not the data manager
    func addAPIPiece(_ apiPiece: APIPiece, to instrumentId: UUID) {
        let newPiece = MusicPiece(
            title: apiPiece.title,
            composer: apiPiece.composer,
            instrumentId: instrumentId,
            isCustom: false
        )
        
        addPiece(newPiece) // Call the local addPiece method
        print("Added API piece: \(apiPiece.title)")
    }
    
    private func savePieces() {
        if let encoded = try? JSONEncoder().encode(pieces) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    private func loadPieces() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode([MusicPiece].self, from: data) {
            pieces = decoded
        }
    }
}
