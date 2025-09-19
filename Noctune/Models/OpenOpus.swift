//
//  OpenOpus.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import Foundation


// MARK: - API Models (for OpenOpus API)
struct OpenOpusResponse: Codable {
    let status: OpenOpusStatus
    let composers: [OpenOpusComposer]?
    let works: [OpenOpusWork]?
}

struct OpenOpusStatus: Codable {
    let success: Bool
    let message: String?
}

struct OpenOpusComposer: Codable, Identifiable {
    let id: String
    let name: String
    let complete_name: String?
    let birth: String?
    let death: String?
    let epoch: String?
    let portrait: String?
}

struct OpenOpusWork: Codable, Identifiable {
    let id: String
    let title: String
    let subtitle: String?
    let searchterms: String?
    let popular: String?
    let recommended: String?
    let genre: String?
}
