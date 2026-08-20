import Foundation
import UserNotifications
import Observation

// MARK: - Notification Preferences

struct NotificationPreferences: Codable {
    var isEnabled: Bool = false
    var eveningBeforeEnabled: Bool = true
    var morningOfEnabled: Bool = true
    
    // Per-type toggles
    var ekadashiEnabled: Bool = true
    var purnimaEnabled: Bool = true
    var amavasyaEnabled: Bool = true
    var pradoshEnabled: Bool = true
    var chaturthiEnabled: Bool = true
    var festivalsEnabled: Bool = true
    
    func isTypeEnabled(_ fastingType: String) -> Bool {
        switch fastingType {
        case "ekadashi": return ekadashiEnabled
        case "purnima": return purnimaEnabled
        case "amavasya": return amavasyaEnabled
        case "pradosh": return pradoshEnabled
        case "chaturthi": return chaturthiEnabled
        case "festival", "celebration": return festivalsEnabled
        default: return false
        }
    }
}

// MARK: - Notification Service

@Observable
class NotificationService {
    var preferences = NotificationPreferences()
    var authorizationStatus: UNAuthorizationStatus = .notDetermined
    var scheduledCount: Int = 0
    
    private let center = UNUserNotificationCenter.current()
    private let preferencesKey = "vrata_notification_preferences"
    
    init() {
        loadPreferences()
    }
    
    // MARK: - Authorization
    
    @MainActor
    func requestPermission() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            await refreshAuthorizationStatus()
            if granted {
                preferences.isEnabled = true
                savePreferences()
            }
            return granted
        } catch {
            return false
        }
    }
    
    @MainActor
    func refreshAuthorizationStatus() async {
        let settings = await center.notificationSettings()
        authorizationStatus = settings.authorizationStatus
        
        // If user revoked permission in Settings, disable our toggle
        if authorizationStatus == .denied {
            preferences.isEnabled = false
            savePreferences()
        }
    }
    
    // MARK: - Scheduling
    
    func scheduleNotifications(for events: [UpcomingEvent]) {
        guard preferences.isEnabled else {
            // Remove all if disabled
            center.removeAllPendingNotificationRequests()
            scheduledCount = 0
            return
        }
        
        // Clear existing and reschedule fresh
        center.removeAllPendingNotificationRequests()
        
        var requests: [UNNotificationRequest] = []
        let calendar = Calendar.current
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        for event in events {
            // Skip if this type is not enabled
            guard preferences.isTypeEnabled(event.fastingType) else { continue }
            
            // Skip events today (daysAway == 0) — too late to notify
            guard event.daysAway >= 1 else { continue }
            
            // Parse event date
            guard let eventDate = dateFormatter.date(from: event.date) else { continue }
            
            let dateString = event.date // for deterministic ID
            let typeKey = event.festivalName?.lowercased()
                .replacingOccurrences(of: " ", with: "_") ?? event.fastingType
            
            // Evening Before notification (7 PM the day before)
            if preferences.eveningBeforeEnabled && event.daysAway >= 1 {
                guard let eveningDate = calendar.date(byAdding: .day, value: -1, to: eventDate) else { continue }
                var eveningComponents = calendar.dateComponents([.year, .month, .day], from: eveningDate)
                eveningComponents.hour = 19
                eveningComponents.minute = 0
                
                let content = buildEveningContent(for: event)
                let trigger = UNCalendarNotificationTrigger(dateMatching: eveningComponents, repeats: false)
                let id = "vrata_evening_\(dateString)_\(typeKey)"
                requests.append(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            }
            
            // Morning Of notification (6 AM on the day)
            if preferences.morningOfEnabled {
                var morningComponents = calendar.dateComponents([.year, .month, .day], from: eventDate)
                morningComponents.hour = 6
                morningComponents.minute = 0
                
                let content = buildMorningContent(for: event)
                let trigger = UNCalendarNotificationTrigger(dateMatching: morningComponents, repeats: false)
                let id = "vrata_morning_\(dateString)_\(typeKey)"
                requests.append(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            }
            
            // iOS limit is 64 pending notifications
            if requests.count >= 62 { break }
        }
        
        // Schedule all
        for request in requests {
            center.add(request)
        }
        
        scheduledCount = requests.count
    }
    
    // MARK: - Notification Content
    
    private func buildEveningContent(for event: UpcomingEvent) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.sound = .default
        
        if let festival = event.festivalName {
            content.title = "Prepare for \(festival)"
            content.subtitle = event.deity
            content.body = "Tomorrow is \(festival). Prepare for the sacred observance with a Sattvic evening meal."
        } else {
            switch event.fastingType {
            case "ekadashi":
                content.title = "Prepare for Ekadashi Vrat"
                content.subtitle = "Lord Vishnu"
                content.body = "Avoid purchasing grains tonight. Prepare sabudana, fruits, and rock salt for tomorrow's fast."
            case "pradosh":
                content.title = "Prepare for Pradosh Vrat"
                content.subtitle = "Lord Shiva"
                content.body = "Tomorrow is Trayodashi. Prepare bel leaves and panchamrit for the twilight puja."
            case "purnima":
                content.title = "Prepare for Purnima Vrat"
                content.subtitle = "Chandra Deva"
                content.body = "Full Moon tomorrow. Prepare kheer for prasad. Plan a single Sattvic meal after midday."
            case "amavasya":
                content.title = "Prepare for Amavasya"
                content.subtitle = "Pitru Tarpana"
                content.body = "New Moon tomorrow. Prepare til (sesame) and water for ancestral offerings."
            case "chaturthi":
                content.title = "Prepare for Chaturthi Vrat"
                content.subtitle = "Lord Ganesha"
                content.body = "Prepare modak and durva grass for Ganesha puja. Fast continues until moonrise."
            default:
                content.title = "Sacred Day Tomorrow"
                content.subtitle = event.deity
                content.body = "Prepare for tomorrow's observance with a light, Sattvic meal tonight."
            }
        }
        
        return content
    }
    
    private func buildMorningContent(for event: UpcomingEvent) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.sound = .default
        
        if let festival = event.festivalName {
            content.title = "\(festival) Today"
            content.subtitle = event.deity
            content.body = "May this sacred day bring blessings. Observe with devotion and a pure heart."
        } else {
            switch event.fastingType {
            case "ekadashi":
                content.title = "Ekadashi Vrat Today"
                content.subtitle = "Lord Vishnu"
                content.body = "No rice, wheat, beans, or common salt today. Sustain with fruits, sabudana, and rock salt."
            case "pradosh":
                content.title = "Pradosh Vrat Today"
                content.subtitle = "Lord Shiva"
                content.body = "Fast from sunrise. Perform Shiva puja during Pradosh Kaal — 1.5 hours after sunset."
            case "purnima":
                content.title = "Purnima Vrat Today"
                content.subtitle = "Chandra Deva"
                content.body = "Fast with fruits and milk. Take one Sattvic meal after midday. Avoid eating after sunset."
            case "amavasya":
                content.title = "Amavasya Today"
                content.subtitle = "Pitru Tarpana"
                content.body = "Offer til and water for tarpana. Light food after midday. Remember the ancestors with gratitude."
            case "chaturthi":
                content.title = "Chaturthi Vrat Today"
                content.subtitle = "Lord Ganesha"
                content.body = "Fast until moonrise. Offer modak to Ganesha. Sight the moon before breaking the fast."
            default:
                content.title = "Sacred Day Today"
                content.subtitle = event.deity
                content.body = "Observe with devotion. Follow a Sattvic diet and dedicate the day to spiritual practice."
            }
        }
        
        return content
    }
    
    // MARK: - Hydration Reminders
    
    /// Schedule repeating hydration reminders during an active fast.
    func scheduleHydrationReminders(intervalMinutes: Int = 60) {
        // Remove any existing hydration reminders
        cancelHydrationReminders()
        
        guard preferences.isEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Stay Hydrated"
        content.body = "Drink a glass of water to support your fast."
        content.sound = .default
        content.categoryIdentifier = "HYDRATION"
        
        // Schedule up to 8 reminders (one per hour for a typical fast)
        for i in 1...8 {
            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: TimeInterval(i * intervalMinutes * 60),
                repeats: false
            )
            let request = UNNotificationRequest(
                identifier: "vrata_hydration_\(i)",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }
    
    /// Cancel all hydration reminders (called when a fast ends).
    func cancelHydrationReminders() {
        let ids = (1...8).map { "vrata_hydration_\($0)" }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    // MARK: - Fast Milestone Notifications

    /// Schedule notifications at 12h (fat burning), 18h (ketosis), and 36h (autophagy) after fast start.
    func scheduleFastMilestoneNotifications(fastStartTime: Date) {
        cancelFastMilestoneNotifications()
        guard preferences.isEnabled else { return }

        let milestones: [(hours: Double, title: String, body: String)] = [
            (12, "Fat Burning Begins",
             "Your body has switched to fat oxidation — Agni is rekindled."),
            (18, "Ketosis Entered",
             "Ketones are fueling your brain. Sattva (clarity) deepens."),
            (36, "Autophagy Activated",
             "Deep cellular renewal is underway — tapas purifies the body.")
        ]

        for milestone in milestones {
            let fireDate = fastStartTime.addingTimeInterval(milestone.hours * 3600)
            guard fireDate > Date() else { continue }

            let content = UNMutableNotificationContent()
            content.title = milestone.title
            content.body = milestone.body
            content.sound = .default

            let interval = fireDate.timeIntervalSinceNow
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
            let id = "vrata_milestone_\(Int(milestone.hours))h"
            center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        }
    }

    /// Cancel all fast milestone notifications.
    func cancelFastMilestoneNotifications() {
        center.removePendingNotificationRequests(withIdentifiers: [
            "vrata_milestone_12h", "vrata_milestone_18h", "vrata_milestone_36h"
        ])
    }

    // MARK: - Persistence
    
    func savePreferences() {
        if let data = try? JSONEncoder().encode(preferences) {
            UserDefaults.standard.set(data, forKey: preferencesKey)
        }
    }
    
    func loadPreferences() {
        if let data = UserDefaults.standard.data(forKey: preferencesKey),
           let prefs = try? JSONDecoder().decode(NotificationPreferences.self, from: data) {
            preferences = prefs
        }
    }
}
