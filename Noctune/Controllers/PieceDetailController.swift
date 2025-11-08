//
//  PieceDetailController.swift
//  Noctune
//
//  Created by Georgia Kanellis on 8/11/2025.
//

import Foundation

@MainActor
final class PieceDetailController: ObservableObject {
    @Published private(set) var isLoading = false
    @Published private(set) var piece: APIPiece?
    @Published private(set) var errorMessage: String?

    private var task: Task<Void, Never>?
    private let service: IMSLPServiceProtocol

    // Removed default parameter; service must be injected by the caller.
    init(service: IMSLPServiceProtocol) {
        self.service = service
    }

    func load(pageTitle: String) {
        task?.cancel()
        isLoading = true
        errorMessage = nil
        piece = nil

        task = Task { [weak self] in
            guard let self else { return }
            do {
                let result = try await service.getPieceMetadata(pageTitle: pageTitle)
                guard !Task.isCancelled else { return }
                self.piece = result
                self.isLoading = false
            } catch {
                guard !Task.isCancelled else { return }
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
    }

    deinit {
        task?.cancel()
    }
}
