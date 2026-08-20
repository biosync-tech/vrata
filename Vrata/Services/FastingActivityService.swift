import ActivityKit
import SwiftUI

// MARK: - Activity Attributes
// Defines the data contract for the Vrata Fasting Live Activity.
// An identical definition (same struct layout) also lives in VrataWidgets/FastingLiveActivity.swift
// for the widget extension to consume.
struct FastingActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var metabolicPhaseName: String
        var metabolicPhaseIcon: String
        var fastTypeName: String
        var fastTypeIcon: String
        var fastColorHex: String
        var progress: Double
        var fastDurationHours: Int
    }

    var fastTypeId: String
    var fastHindiName: String
    var startTime: Date
}

// MARK: - Service

/// Manages the lifecycle of the Vrata Fasting Live Activity.
/// Called from AppState.startFast / stopFast and on metabolic phase transitions.
final class FastingActivityService {
    static let shared = FastingActivityService()
    private init() {}
    private var currentActivity: Activity<FastingActivityAttributes>?

    func startActivity(fast: FastingType, startTime: Date) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = FastingActivityAttributes(
            fastTypeId: fast.id,
            fastHindiName: fast.hindiName,
            startTime: startTime
        )
        let initialState = FastingActivityAttributes.ContentState(
            metabolicPhaseName: MetabolicPhase.fed.rawValue,
            metabolicPhaseIcon: MetabolicPhase.fed.icon,
            fastTypeName: fast.name,
            fastTypeIcon: fast.icon,
            fastColorHex: fast.id.fastColorHex,
            progress: 0.0,
            fastDurationHours: fast.durationHours
        )
        let content = ActivityContent(
            state: initialState,
            staleDate: startTime.addingTimeInterval(Double(fast.durationHours) * 3600 + 3600)
        )
        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
        } catch {
            // Live Activity is an enhancement — fail silently
        }
    }

    func updateActivity(phase: MetabolicPhase, progress: Double) {
        guard let activity = currentActivity else { return }
        let cur = activity.content.state
        let newState = FastingActivityAttributes.ContentState(
            metabolicPhaseName: phase.rawValue,
            metabolicPhaseIcon: phase.icon,
            fastTypeName: cur.fastTypeName,
            fastTypeIcon: cur.fastTypeIcon,
            fastColorHex: cur.fastColorHex,
            progress: progress,
            fastDurationHours: cur.fastDurationHours
        )
        let content = ActivityContent(state: newState, staleDate: Date().addingTimeInterval(3600))
        Task { await activity.update(content) }
    }

    func endActivity() {
        guard let activity = currentActivity else { return }
        let cur = activity.content.state
        let finalState = FastingActivityAttributes.ContentState(
            metabolicPhaseName: "Complete",
            metabolicPhaseIcon: "checkmark.seal.fill",
            fastTypeName: cur.fastTypeName,
            fastTypeIcon: cur.fastTypeIcon,
            fastColorHex: cur.fastColorHex,
            progress: 1.0,
            fastDurationHours: cur.fastDurationHours
        )
        let finalContent = ActivityContent(state: finalState, staleDate: nil)
        Task {
            await activity.end(finalContent, dismissalPolicy: .after(Date().addingTimeInterval(60)))
        }
        currentActivity = nil
    }
}

// MARK: - Fast color hex by ID
private extension String {
    var fastColorHex: String {
        switch self {
        case "ekadashi":     return "#A78BFA"
        case "purnima":      return "#FBBF24"
        case "amavasya":     return "#6366F1"
        case "pradosh":      return "#14B8A6"
        case "somvar":       return "#F472B6"
        case "satyanarayan": return "#FB923C"
        default:             return "#D4AF37"
        }
    }
}
