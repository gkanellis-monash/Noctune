//
//  PieceRepository.swift
//  Noctune
//
//  Created by Georgia Kanellis on 8/11/2025.
//

import Foundation

protocol PieceRepository {
    func add(_ piece: MusicPiece) -> Bool
    func addAPIPiece(_ apiPiece: APIPiece, to instrumentId: UUID) async throws -> Bool
    func delete(_ piece: MusicPiece)
    @discardableResult func deleteAllPieces(for instrumentId: UUID) -> Int
    func pieces(for instrumentId: UUID) -> [MusicPiece]
}
