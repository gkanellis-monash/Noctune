//
//  ReminderConfigurationView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct ReminderConfigurationView: View {
    @StateObject private var notificationManager = NotificationManager.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingTimePicker = false
    @State private var showNotificationDeniedAlert = false

    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.noctunePrimaryBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // MARK: - Notifications Toggle
                        notificationsSection
                        
                        // MARK: - Days Selection (only shown if enabled)
                        if notificationManager.areNotificationsEnabled {
                            reminderDaysSection
                            
                            // MARK: - Time Selection
                            timingSection
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Practice Reminders")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.noctuneOnSurface)
                            .padding(8)
                    }
                }
            }
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        }
        .alert("Notifications Disabled", isPresented: $showNotificationDeniedAlert) {
            Button("Open Settings") {
                if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsURL)
                }
            }
            Button("Cancel", role: .cancel) {
                notificationManager.areNotificationsEnabled = false
            }
        } message: {
            Text("Notifications are disabled in Settings. Please enable them to receive practice reminders.")
        }
    }
    
    // MARK: - Notifications Section
    
    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("NOTIFICATIONS")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                .padding(.horizontal, 4)
            
            HStack {
                Text("Practice Reminders")
                    .font(.body)
                    .foregroundColor(.noctuneOnSurface)
                
                Spacer()
                
                Toggle("", isOn: $notificationManager.areNotificationsEnabled)
                    .labelsHidden()
                    .tint(.noctuneAccent)
                    .onChange(of: notificationManager.areNotificationsEnabled) { newValue in
                        if newValue {
                            notificationManager.requestPermission { granted in
                                if !granted {
                                    // Show alert to go to Settings
                                    showNotificationDeniedAlert = true
                                }
                            }
                        } else {
                            notificationManager.disableNotifications()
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
            .cornerRadius(24)
            .shadow(color: Color.noctuneOnLanding.opacity(0.1), radius: 8, x: 0, y: 4)
            
            Text("Receive daily reminders to practice your instruments")
                .font(.caption)
                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                .padding(.horizontal, 4)
        }
    }
    
    // MARK: - Reminder Days Section
    
    private var reminderDaysSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("REMINDER DAYS")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                .padding(.horizontal, 4)
            
            VStack(spacing: 0) {
                ForEach(Array(Weekday.allCases.enumerated()), id: \.element) { index, day in
                    DayToggleCell(
                        day: day,
                        isSelected: notificationManager.reminderDays.contains(day),
                        isFirst: index == 0,
                        isLast: index == Weekday.allCases.count - 1
                    ) { isSelected in
                        if isSelected {
                            var newDays = notificationManager.reminderDays
                            newDays.insert(day)
                            notificationManager.setReminderDays(newDays)
                        } else {
                            var newDays = notificationManager.reminderDays
                            newDays.remove(day)
                            notificationManager.setReminderDays(newDays)
                        }
                    }
                    
                    if index < Weekday.allCases.count - 1 {
                        Divider()
                            .background(Color.noctuneOnSurface.opacity(0.1))
                            .padding(.leading, 16)
                    }
                }
            }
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
            
            Text("Select which days you want to receive practice reminders")
                .font(.caption)
                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                .padding(.horizontal, 4)
        }
    }
    
    // MARK: - Timing Section

    private var timingSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("TIMING")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                .padding(.horizontal, 4)
            
            Button {
                showingTimePicker = true
            } label: {
                HStack {
                    Text("Reminder Time")
                        .font(.body)
                        .foregroundColor(.noctuneOnSurface)
                    
                    Spacer()
                    
                    Text(formatTime(notificationManager.reminderTime))
                        .font(.body)
                        .foregroundColor(.noctuneOnLanding)
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.noctuneOnSurface.opacity(0.4))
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
            .buttonStyle(.plain)
            .sheet(isPresented: $showingTimePicker) {
                TimePickerModal(
                    selectedTime: $notificationManager.reminderTime,
                    onTimeSelected: { newTime in
                        notificationManager.setReminderTime(newTime)
                    }
                )
            }
            
            Text("Choose what time you'd like to receive reminders")
                .font(.caption)
                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                .padding(.horizontal, 4)
        }
    }

    // MARK: - Helper

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Day Toggle Cell

struct DayToggleCell: View {
    let day: Weekday
    let isSelected: Bool
    let isFirst: Bool
    let isLast: Bool
    let onToggle: (Bool) -> Void
    
    var body: some View {
        Button {
            onToggle(!isSelected)
        } label: {
            HStack {
                Text(day.rawValue)
                    .font(.body)
                    .foregroundColor(.noctuneOnSurface)
                
                Spacer()
                
                ZStack {
                    Circle()
                        .strokeBorder(isSelected ? Color.noctuneAccent : Color.noctuneOnSurface.opacity(0.3), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    if isSelected {
                        Circle()
                            .fill(Color.noctuneAccent)
                            .frame(width: 14, height: 14)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    ReminderConfigurationView()
}
