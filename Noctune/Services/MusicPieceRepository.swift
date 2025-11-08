//
//  MusicPieceRepository.swift
//  Noctune
//
//  Created by Georgia Kanellis on 8/11/2025.


import Foundation

final class MusicPieceRepository: PieceRepository {
    private let manager: MusicPieceDataManager

    init(manager: MusicPieceDataManager = .shared) {
        self.manager = manager
    }

    func add(_ piece: MusicPiece) -> Bool {
        manager.add(piece)
    }

    func addAPIPiece(_ apiPiece: APIPiece, to instrumentId: UUID) async throws -> Bool {
        // manager.addAPIPiece is @MainActor; hop if needed.
        try await manager.addAPIPiece(apiPiece, to: instrumentId)
    }

    func delete(_ piece: MusicPiece) {
        manager.delete(piece)
    }

    @discardableResult
    func deleteAllPieces(for instrumentId: UUID) -> Int {
        manager.deleteAllPieces(for: instrumentId)
    }

    func pieces(for instrumentId: UUID) -> [MusicPiece] {
        manager.pieces(for: instrumentId)
    }
}
