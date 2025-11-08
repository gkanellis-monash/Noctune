//
//  AddPieceController.swift
//  Noctune
//
//  Created by Georgia Kanellis on 8/11/2025.
//

//
//  AddPieceController.swift
//  Noctune
//

import Foundation

enum SaveResult {
    case success
    case duplicate
    case validation(String)
    case failure(String)
}

@MainActor
final class AddPieceController: ObservableObject {
    @Published private(set) var isSaving = false
    private let repository: PieceRepository

    // Removed default parameter; repository must be injected by the caller.
    init(repository: PieceRepository) {
        self.repository = repository
    }

    func saveCustomPiece(
        title: String,
        composer: String,
        notes: String?,
        instrumentId: UUID
    ) async -> SaveResult {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedComposer = composer.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNotes = notes?.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedTitle.isEmpty, !trimmedComposer.isEmpty else {
            return .validation("Please enter both piece title and composer name.")
        }

        let piece = MusicPiece(
            title: trimmedTitle,
            composer: trimmedComposer,
            instrumentId: instrumentId,
            isCustom: true,
            notes: (trimmedNotes?.isEmpty == false) ? trimmedNotes : nil
        )

        isSaving = true
        defer { isSaving = false }

        let added = repository.add(piece)
        return added ? .success : .duplicate
    }

    func saveAPIPiece(
        _ apiPiece: APIPiece,
        instrumentId: UUID
    ) async -> SaveResult {
        isSaving = true
        defer { isSaving = false }

        do {
            let added = try await repository.addAPIPiece(apiPiece, to: instrumentId)
            return added ? .success : .duplicate
        } catch {
            return .failure("Failed to add piece: \(error.localizedDescription)")
        }
    }
}
