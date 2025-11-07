//
//  StatisticsManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import Foundation

class StatisticsManager: ObservableObject {
    static let shared = StatisticsManager()
    
    private init() {}
    
    // MARK: - Data Source (Single Source of Truth)
    
    /// Fetches ALL recordings from all pieces across all instruments
    private func getAllRecordings() -> [Recording] {
        InstrumentDataManager.shared.items.flatMap { instrument in
            MusicPieceDataManager.shared.pieces(for: instrument.id).flatMap { piece in
                piece.recordings
            }
        }
    }
    
    // MARK: - Total Statistics (Simple agg)
    
    var totalPracticeTime: TimeInterval {
        getAllRecordings().reduce(0) { $0 + $1.duration }
    }
    
    var totalRecordingCount: Int {
        getAllRecordings().count
    }
    
    // MARK: - Grouped Statistics
    
    /// Returns practice time grouped by instrument ID
    /// Uses Dictionary(grouping:by:) for efficient O(n) grouping
    func practiceTimeByInstrument() -> [UUID: TimeInterval] {
        let allRecordings = getAllRecordings()
        let pieces = InstrumentDataManager.shared.items.flatMap { instrument in
            MusicPieceDataManager.shared.pieces(for: instrument.id)
        }
        
        // Build recording → instrumentId mapping
        var recordingToInstrument: [UUID: UUID] = [:]
        for piece in pieces {
            for recording in piece.recordings {
                recordingToInstrument[recording.id] = piece.instrumentId
            }
        }
        
        // Group by instrument, sum durations
        return Dictionary(grouping: allRecordings) { recording in
            recordingToInstrument[recording.id] ?? UUID() // Fallback shouldn't happen
        }.mapValues { recordings in
            recordings.reduce(0) { $0 + $1.duration }
        }
    }
    
    /// Returns practice time grouped by piece ID
    func practiceTimeByPiece() -> [UUID: TimeInterval] {
        let pieces = InstrumentDataManager.shared.items.flatMap { instrument in
            MusicPieceDataManager.shared.pieces(for: instrument.id)
        }
        
        return Dictionary(uniqueKeysWithValues: pieces.map { piece in
            (piece.id, piece.recordings.reduce(0) { $0 + $1.duration })
        })
    }
    
    // MARK: - Temporal Statistics (Time-Series Data)
    
    /// Returns daily practice time for the last N days
    /// - Parameter days: Number of days to include (e.g., 30 for monthly chart)
    /// - Returns: Dictionary mapping Date (midnight) to total practice time
    func dailyPracticeTime(lastDays days: Int) -> [Date: TimeInterval] {
        let calendar = Calendar.current
        let now = Date()
        
        // Generate date range (last N days at midnight)
        let dateRange = (0..<days).compactMap { daysAgo in
            calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: now))
        }
        
        // Get all recordings and group by day
        let recordings = getAllRecordings()
        let groupedByDay = Dictionary(grouping: recordings) { recording in
            calendar.startOfDay(for: recording.dateCreated)
        }
        
        // Build result with zero-filling for days with no recordings
        var result: [Date: TimeInterval] = [:]
        for date in dateRange {
            result[date] = groupedByDay[date]?.reduce(0) { $0 + $1.duration } ?? 0
        }
        
        return result
    }
    
    /// Weekly aggregation - groups by week number
    func weeklyPracticeTime(lastWeeks weeks: Int) -> [Date: TimeInterval] {
        let calendar = Calendar.current
        let now = Date()
        
        // Generate week start dates
        let weekRange = (0..<weeks).compactMap { weeksAgo in
            calendar.date(byAdding: .weekOfYear, value: -weeksAgo, to: calendar.startOfDay(for: now))
        }
        
        let recordings = getAllRecordings()
        
        // Group by week start date
        let groupedByWeek = Dictionary(grouping: recordings) { recording in
            calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: recording.dateCreated)
        }
        
        var result: [Date: TimeInterval] = [:]
        for weekStart in weekRange {
            let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: weekStart)
            result[weekStart] = groupedByWeek[components]?.reduce(0) { $0 + $1.duration } ?? 0
        }
        
        return result
    }
}
