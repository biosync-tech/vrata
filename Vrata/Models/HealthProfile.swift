import Foundation

// MARK: - Health Profile

struct HealthProfile: Codable {
    var hasCompletedScreening: Bool = false
    var conditions: Set<HealthCondition> = []
    var isPregnantOrNursing: Bool = false
    var ageGroup: AgeGroup = .adult
    var takingMedication: Bool = false
    
    static func load() -> HealthProfile {
        guard let data = UserDefaults.standard.data(forKey: "vrata_health_profile"),
              let profile = try? JSONDecoder().decode(HealthProfile.self, from: data) else {
            return HealthProfile()
        }
        return profile
    }
    
    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: "vrata_health_profile")
        }
    }
    
    /// Returns a safety warning for the given fast duration, or nil if safe.
    func safetyWarning(forDurationHours hours: Int) -> SafetyWarning? {
        if conditions.contains(.eatingDisorder) {
            return SafetyWarning(
                title: "Eating Disorder Risk",
                message: "Fasting can trigger or worsen disordered eating patterns. Please consult a mental health professional before fasting.",
                severity: .high
            )
        }
        
        if isPregnantOrNursing {
            return SafetyWarning(
                title: "Pregnancy / Nursing",
                message: "Fasting during pregnancy or while nursing is generally not recommended. Please consult your healthcare provider.",
                severity: .high
            )
        }
        
        if conditions.contains(.diabetes) && hours > 16 {
            return SafetyWarning(
                title: "Diabetes Caution",
                message: "Extended fasts (over 16 hours) may cause dangerous blood sugar fluctuations. Monitor glucose levels closely and consult your doctor.",
                severity: .high
            )
        }
        
        if (ageGroup == .under16 || ageGroup == .over65) && hours > 12 {
            return SafetyWarning(
                title: "Age Consideration",
                message: "Fasts longer than 12 hours require extra caution for your age group. Consider a shorter fast or consult a healthcare provider.",
                severity: .medium
            )
        }
        
        if conditions.contains(.heartCondition) && hours > 18 {
            return SafetyWarning(
                title: "Heart Condition",
                message: "Long fasts may affect heart rhythm. Stay hydrated and break your fast if you feel dizzy or have palpitations.",
                severity: .medium
            )
        }
        
        if conditions.contains(.lowBloodPressure) && hours > 14 {
            return SafetyWarning(
                title: "Low Blood Pressure",
                message: "Extended fasting can lower blood pressure further. Rise slowly from sitting and stay well hydrated.",
                severity: .medium
            )
        }
        
        if conditions.contains(.kidneyDisease) {
            return SafetyWarning(
                title: "Kidney Condition",
                message: "Fasting affects fluid balance and electrolytes. Please consult your nephrologist before undertaking a fast.",
                severity: .medium
            )
        }
        
        return nil
    }
}

// MARK: - Supporting Types

enum HealthCondition: String, Codable, CaseIterable, Identifiable {
    case diabetes = "Diabetes"
    case heartCondition = "Heart Condition"
    case eatingDisorder = "Eating Disorder"
    case kidneyDisease = "Kidney Disease"
    case lowBloodPressure = "Low Blood Pressure"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .diabetes: return "drop.fill"
        case .heartCondition: return "heart.fill"
        case .eatingDisorder: return "brain.head.profile.fill"
        case .kidneyDisease: return "cross.vial.fill"
        case .lowBloodPressure: return "waveform.path.ecg"
        }
    }
}

enum AgeGroup: String, Codable, CaseIterable, Identifiable {
    case under16 = "Under 16"
    case adult = "16 — 65"
    case over65 = "Over 65"
    
    var id: String { rawValue }
}

struct SafetyWarning {
    let title: String
    let message: String
    let severity: Severity
    
    enum Severity {
        case medium, high
    }
}
