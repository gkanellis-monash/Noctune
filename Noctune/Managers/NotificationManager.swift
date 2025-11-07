//
//  NotificationManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import Foundation
import UserNotifications

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var areNotificationsEnabled: Bool = false
    @Published var reminderDays: Set<Weekday> = []
    @Published var reminderTime: Date = Calendar.current.date(from: DateComponents(hour: 18, minute: 0))!
    
    private let notificationCenter = UNUserNotificationCenter.current()
    private let reminderIdentifierPrefix = "practice-reminder"
    
    // MARK: - Initialisation
    
    private init() {
        loadSettings()
        checkAuthorizationStatus()
    }
    
    // MARK: - Authorisation
    
    /// Check current notification authorization status
    func checkAuthorizationStatus() {
        notificationCenter.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.areNotificationsEnabled = settings.authorizationStatus == .authorized
            }
        }
    }
    
    /// Request notification permission from user
    func requestPermission(completion: ((Bool) -> Void)? = nil) {
        notificationCenter.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                switch settings.authorizationStatus {
                case .notDetermined:
                    // First time - show system alert
                    self?.notificationCenter.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                        DispatchQueue.main.async {
                            if let error = error {
                                print("❌ Notification permission error: \(error.localizedDescription)")
                                self?.areNotificationsEnabled = false
                                completion?(false)
                                return
                            }
                            
                            self?.areNotificationsEnabled = granted
                            
                            if granted {
                                print("✅ Notification permission granted")
                                self?.scheduleReminders()
                            } else {
                                print("⚠️ Notification permission denied")
                            }
                            
                            completion?(granted)
                        }
                    }
                    
                case .denied:
                    // User previously denied - show alert to go to Settings
                    self?.areNotificationsEnabled = false
                    completion?(false)
                    
                case .authorized, .provisional, .ephemeral:
                    // Already authorized
                    self?.areNotificationsEnabled = true
                    self?.scheduleReminders()
                    completion?(true)
                    
                @unknown default:
                    self?.areNotificationsEnabled = false
                    completion?(false)
                }
            }
        }
    }
    /// Disable all notifications
    func disableNotifications() {
        areNotificationsEnabled = false
        cancelAllReminders()
        saveSettings()
    }
    
    // MARK: - Reminder Configuration
    
    /// Set which days to receive reminders
    func setReminderDays(_ days: Set<Weekday>) {
        reminderDays = days
        saveSettings()
        scheduleReminders()
    }
    
    /// Set what time to receive reminders
    func setReminderTime(_ time: Date) {
        reminderTime = time
        saveSettings()
        scheduleReminders()
    }
    
    // MARK: - Scheduling
    
    /// Schedule notifications for all configured days
    private func scheduleReminders() {
        guard areNotificationsEnabled else { return }
        
        // Cancel existing reminders first
        cancelAllReminders()
        
        // Extract hour and minute from reminderTime
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: reminderTime)
        guard let hour = components.hour, let minute = components.minute else {
            print("❌ Invalid reminder time")
            return
        }
        
        // Schedule notification for each selected day
        for day in reminderDays {
            scheduleReminder(for: day, hour: hour, minute: minute)
        }
        
        print("✅ Scheduled \(reminderDays.count) practice reminders")
    }
    
    /// Schedule a single reminder for a specific weekday
    private func scheduleReminder(for day: Weekday, hour: Int, minute: Int) {
        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = "Time to Practice! 🎵"
        content.body = "Your practice session awaits. Let's make some progress today!"
        content.sound = .default
        content.categoryIdentifier = "PRACTICE_REMINDER"
        
        // Create calendar trigger
        var dateComponents = DateComponents()
        dateComponents.weekday = day.calendarValue  // 1 = Sunday, 2 = Monday, etc.
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents,
            repeats: true
        )
        
        // Create unique identifier for this reminder
        let identifier = "\(reminderIdentifierPrefix)-\(day.rawValue)"
        
        // Create and schedule request
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )
        
        notificationCenter.add(request) { error in
            if let error = error {
                print("❌ Failed to schedule reminder for \(day.rawValue): \(error.localizedDescription)")
            } else {
                print("✅ Scheduled reminder for \(day.rawValue) at \(hour):\(String(format: "%02d", minute))")
            }
        }
    }
    
    /// Cancel all practice reminders
    private func cancelAllReminders() {
        // Get all pending notification identifiers
        notificationCenter.getPendingNotificationRequests { [weak self] requests in
            guard let self = self else { return }
            
            // Filter for practice reminders
            let reminderIdentifiers = requests
                .filter { $0.identifier.hasPrefix(self.reminderIdentifierPrefix) }
                .map { $0.identifier }
            
            // Remove them
            self.notificationCenter.removePendingNotificationRequests(withIdentifiers: reminderIdentifiers)
            
            print("🗑️ Cancelled \(reminderIdentifiers.count) practice reminders")
        }
    }
    
    // MARK: - Persistence
    
    private func saveSettings() {
        UserDefaults.standard.set(areNotificationsEnabled, forKey: "notificationsEnabled")
        
        // Save reminder days as array of strings
        let dayStrings = reminderDays.map { $0.rawValue }
        UserDefaults.standard.set(dayStrings, forKey: "reminderDays")
        
        // Save reminder time
        UserDefaults.standard.set(reminderTime, forKey: "reminderTime")
    }
    
    private func loadSettings() {
        areNotificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
        
        // Load reminder days
        if let dayStrings = UserDefaults.standard.array(forKey: "reminderDays") as? [String] {
            reminderDays = Set(dayStrings.compactMap { Weekday(rawValue: $0) })
        } else {
            // Default: weekdays only
            reminderDays = [.monday, .tuesday, .wednesday, .thursday, .friday]
        }
        
        // Load reminder time
        if let savedTime = UserDefaults.standard.object(forKey: "reminderTime") as? Date {
            reminderTime = savedTime
        }
        // else: uses default from property initialization (6pm)
    }
    
    // MARK: - Debugging
    
    /// Print all pending notifications (useful for debugging)
    func logPendingNotifications() {
        notificationCenter.getPendingNotificationRequests { requests in
            print("📋 Pending Notifications (\(requests.count)):")
            for request in requests {
                print("  - \(request.identifier)")
                if let trigger = request.trigger as? UNCalendarNotificationTrigger {
                    print("    Trigger: \(trigger.dateComponents)")
                }
            }
        }
    }
}

// MARK: - Supporting Types

enum Weekday: String, CaseIterable, Identifiable {
    case sunday = "Sunday"
    case monday = "Monday"
    case tuesday = "Tuesday"
    case wednesday = "Wednesday"
    case thursday = "Thursday"
    case friday = "Friday"
    case saturday = "Saturday"
    
    var id: String { rawValue }
    
    /// Calendar value (1 = Sunday, 2 = Monday, etc.)
    var calendarValue: Int {
        switch self {
        case .sunday: return 1
        case .monday: return 2
        case .tuesday: return 3
        case .wednesday: return 4
        case .thursday: return 5
        case .friday: return 6
        case .saturday: return 7
        }
    }
    
    /// Short display name (3 letters)
    var shortName: String {
        String(rawValue.prefix(3))
    }
}
