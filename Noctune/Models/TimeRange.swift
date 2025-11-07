//
//  TimeRange.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import Foundation
import SwiftUI

enum TimeRange: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
    
    var calendarComponent: Calendar.Component {
        switch self {
        case .week, .month: return .day
        case .year: return .weekOfYear
        }
    }
    
    var dateFormat: Date.FormatStyle {
        switch self {
        case .week, .month:
            return .dateTime.day().month(.abbreviated)
        case .year:
            return .dateTime.month(.abbreviated)
        }
    }
}

// MARK: - SegmentDisplayable Conformance

extension TimeRange: SegmentDisplayable {
    var displayContent: AnyView {
        AnyView(Text(self.rawValue))
    }
}
