//
//  ProfileView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 17/9/2025.
//

import SwiftUI
import Charts

struct ProfileView: View {
    @StateObject private var statsManager = StatisticsManager.shared
    @State private var selectedTimeRange: TimeRange = .week
    @State private var showingAcknowledgments = false
    @State private var showingReminderConfig = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                WaveBackgroundStatic()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // MARK: - Statistics Section
                        statisticsSection
                        
                        // MARK: - Practice Trends Chart
                        practiceTrendsSection
                        
                        // MARK: - Instrument Breakdown
                        instrumentBreakdownSection
                        
                        // MARK: - Settings Section
                        settingsSection
                        
                        // MARK: - Acknowledgments Button
                        acknowledgementsButton
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("My Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .sheet(isPresented: $showingAcknowledgments) {
                AcknowledgmentsView()
            }
            .sheet(isPresented: $showingReminderConfig) {
                ReminderConfigurationView()
            }
        }
    }
    
    // MARK: - Statistics Section
    
    private var statisticsSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                StatCard(
                    title: "Total Practice",
                    value: formatDuration(statsManager.totalPracticeTime),
                    icon: "clock.fill",
                    color: .noctuneOnLanding
                )
                
                StatCard(
                    title: "Recordings",
                    value: "\(statsManager.totalRecordingCount)",
                    icon: "waveform",
                    color: .noctuneOnLanding
                )
            }
            .frame(height: 120)
        }
    }
    
    // MARK: - Practice Trends Section
    
    private var practiceTrendsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Practice Trends")
                .font(.headline)
                .foregroundColor(.noctuneOnSurface)
                        
            // Time range picker
            SegmentedControl(
                options: TimeRange.allCases,
                selection: $selectedTimeRange
            )
            
            
            // Chart
            practiceChart
                .frame(height: 200)
                .padding(.top, 8)
        }
        .padding()
        .background(
            ZStack {
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(.ultraThinMaterial)
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(Color.noctuneSurface.opacity(0.9))
           }
        )
        .contentShape(Rectangle())
        .cornerRadius(16)
        .shadow(color: Color.noctuneOnLanding.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    @ViewBuilder
    private var practiceChart: some View {
        let chartData = getChartData(for: selectedTimeRange)
        
        if chartData.isEmpty {
            // Empty state
            VStack(spacing: 12) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 48))
                    .foregroundColor(.noctuneOnSecondary.opacity(0.5))
                Text("No practice data yet")
                    .font(.subheadline)
                    .foregroundColor(.noctuneOnSecondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Chart(chartData) { dataPoint in
                BarMark(
                    x: .value("Date", dataPoint.date, unit: selectedTimeRange.calendarComponent),
                    y: .value("Minutes", dataPoint.minutes)
                )
                .foregroundStyle(Color.noctuneAccent.gradient)
                .cornerRadius(4)
            }
            .chartXAxis {
                AxisMarks(values: .automatic) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let date = value.as(Date.self) {
                            Text(formatXAxisLabel(date: date, for: selectedTimeRange))
                                .font(.caption)
                                .foregroundColor(.noctuneOnPrimary)
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let minutes = value.as(Double.self) {
                            Text(formatYAxisLabel(minutes: minutes))
                                .font(.caption)
                                .foregroundColor(.noctuneOnPrimary)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Instrument Breakdown Section
    
    private var instrumentBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Practice by Instrument")
                .font(.headline)
                .foregroundColor(.noctuneOnSurface)
            
            let instrumentStats = getInstrumentBreakdown()
            
            if instrumentStats.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "music.note.list")
                        .font(.system(size: 48))
                        .foregroundColor(.gray.opacity(0.5))
                    Text("No instruments added yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            } else {
                ForEach(instrumentStats) { stat in
                    InstrumentStatRow(stat: stat)
                }
            }
        }
        .padding()
        .background(
            ZStack {
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(.ultraThinMaterial)
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(Color.noctuneSurface.opacity(0.9))
           }
        )
        .cornerRadius(16)
        .shadow(color: Color.noctuneOnLanding.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Settings Section (UIKit Integration)
        
    private var settingsSection: some View {
        SettingsViewControllerWrapper(
            onNotificationSettingsTapped: {
                showingReminderConfig = true
            }
        )
        .frame(height: 180)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.ultraThinMaterial)
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.noctuneSurface.opacity(0.9))
            }
        )
        .cornerRadius(24)
        .shadow(color: Color.noctuneOnLanding.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Acknowledgments Button
    
    private var acknowledgementsButton: some View {
        Button(action: { showingAcknowledgments = true }) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.noctuneOnLanding)
                Text("Acknowledgments & Licenses")
                    .foregroundColor(.noctuneOnSurface)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(
                ZStack {
                   RoundedRectangle(cornerRadius: 24, style: .continuous)
                       .fill(.ultraThinMaterial)
                   RoundedRectangle(cornerRadius: 24, style: .continuous)
                       .fill(Color.noctuneSurface.opacity(0.9))
               }
            )
            .cornerRadius(24)
            .shadow(color: Color.noctuneOnLanding.opacity(0.1), radius: 8, x: 0, y: 4)
        }
    }
    
    // MARK: - Helper Methods
    
    private func getChartData(for range: TimeRange) -> [DailyPractice] {
        let practiceData: [Date: TimeInterval]
        
        switch range {
        case .week:
            practiceData = statsManager.dailyPracticeTime(lastDays: 7)
        case .month:
            practiceData = statsManager.dailyPracticeTime(lastDays: 30)
        case .year:
            practiceData = statsManager.weeklyPracticeTime(lastWeeks: 52)
        }
        
        return practiceData
            .map { DailyPractice(date: $0.key, minutes: $0.value / 60) }
            .sorted { $0.date < $1.date }
    }
    
    private func getInstrumentBreakdown() -> [InstrumentStat] {
        let practiceByInstrument = statsManager.practiceTimeByInstrument()
        let instruments = InstrumentDataManager.shared.items
        
        return instruments.compactMap { instrument -> InstrumentStat? in
            guard let totalTime = practiceByInstrument[instrument.id], totalTime > 0 else {
                return nil
            }
            
            let pieceCount = MusicPieceDataManager.shared.pieces(for: instrument.id).count
            
            return InstrumentStat(
                id: instrument.id,
                name: instrument.name,
                icon: instrument.iconName,
                totalTime: totalTime,
                pieceCount: pieceCount
            )
        }
        .sorted { $0.totalTime > $1.totalTime }
    }
    
    // MARK: - Formatting Methods
    
    private func formatXAxisLabel(date: Date, for range: TimeRange) -> String {
        let formatter = DateFormatter()
        
        switch range {
        case .week:
            formatter.dateFormat = "EEE"
            return formatter.string(from: date)
            
        case .month:
            formatter.dateFormat = "d MMM"
            return formatter.string(from: date)
            
        case .year:
            formatter.dateFormat = "MMM"
            return formatter.string(from: date)
        }
    }
    
    private func formatYAxisLabel(minutes: Double) -> String {
        let hours = Int(minutes) / 60
        let mins = Int(minutes) % 60
        
        if hours > 0 {
            return "\(hours) hr"
        } else if mins > 0 {
            return "\(mins)m"
        } else {
            return "0m"
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
