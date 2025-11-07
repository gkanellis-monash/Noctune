//
//  TimePickerModal.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct TimePickerModal: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedTime: Date
    let onTimeSelected: (Date) -> Void
    
    @State private var selectedHour: Int = 18
    @State private var selectedMinute: Int = 0
    
    // Generate arrays for pickers
    private let hours = Array(0...23)
    private let minutes = Array(0...59)
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.noctunePrimaryBackground.ignoresSafeArea()
                
                VStack(spacing: 32) {
                    Spacer()
                    
                    // MARK: - Time Display
                    VStack(spacing: 8) {
                        Text("Reminder Time")
                            .font(.headline)
                            .foregroundColor(.noctuneOnSurface)
                        
                        Text(formatDisplayTime())
                            .font(.system(size: 48, weight: .light, design: .rounded))
                            .foregroundColor(.noctuneAccent)
                    }
                    
                    // MARK: - Time Pickers
                    HStack(spacing: 20) {
                        // Hour Picker
                        VStack(spacing: 8) {
                            Text("Hour")
                                .font(.caption)
                                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                            
                            ScrollWheelPicker(
                                items: hours,
                                selection: $selectedHour
                            )
                            .frame(width: 80)
                        }
                        
                        // Colon separator
                        Text(":")
                            .font(.system(size: 48, weight: .light))
                            .foregroundColor(.noctuneOnSurface.opacity(0.4))
                            .padding(.top, 20)
                        
                        // Minute Picker
                        VStack(spacing: 8) {
                            Text("Minute")
                                .font(.caption)
                                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                            
                            ScrollWheelPicker(
                                items: minutes,
                                selection: $selectedMinute
                            )
                            .frame(width: 80)
                        }
                    }
                    .padding(.vertical, 20)
                    
                    Spacer()
                    
                    // MARK: - Set Time Button
                    Button {
                        let newTime = createDate(hour: selectedHour, minute: selectedMinute)
                        onTimeSelected(newTime)
                        dismiss()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "clock.fill")
                                .font(.title3)
                            
                            Text("Set Reminder Time")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.noctuneOnAccent)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.noctuneAccent)
                        .cornerRadius(25)
                        .shadow(color: Color.noctuneOnLanding.opacity(0.2), radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Select Time")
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
            .toolbarBackground(.hidden, for: .navigationBar)
            .onAppear {
                // Initialize with current time
                let calendar = Calendar.current
                let components = calendar.dateComponents([.hour, .minute], from: selectedTime)
                selectedHour = components.hour ?? 18
                selectedMinute = components.minute ?? 0
            }
        }
    }
    
    // MARK: - Helpers
    
    private func formatDisplayTime() -> String {
        String(format: "%02d:%02d", selectedHour, selectedMinute)
    }
    
    private func createDate(hour: Int, minute: Int) -> Date {
        let calendar = Calendar.current
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        return calendar.date(from: components) ?? Date()
    }
}
