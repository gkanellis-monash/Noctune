//
//  IMSLPServiceProtocol.swift
//  Noctune
//
//  Created by Georgia Kanellis on 8/11/2025.
//


import Foundation

protocol IMSLPServiceProtocol: AnyObject {
    func getPieceMetadata(pageTitle: String) async throws -> APIPiece
}
