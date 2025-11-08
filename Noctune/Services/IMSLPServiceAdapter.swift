//
//  IMSLPServiceAdapter.swift
//  Noctune
//
//  Created by Georgia Kanellis on 8/11/2025.
//

import Foundation

final class IMSLPServiceAdapter: IMSLPServiceProtocol {
    func getPieceMetadata(pageTitle: String) async throws -> APIPiece {
        try await IMSLPService.shared.getPieceMetadata(pageTitle: pageTitle)
    }
}
