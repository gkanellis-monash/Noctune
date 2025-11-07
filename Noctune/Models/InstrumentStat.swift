//
//  InstrumentStat.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import Foundation

struct InstrumentStat: Identifiable {
    let id: UUID
    let name: String
    let icon: String
    let totalTime: TimeInterval
    let pieceCount: Int
}
