import Foundation
import HealthKit
import Observation

// MARK: - Data Models

struct BiometricDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
}

struct FastRecoveryScore: Identifiable {
    let id = UUID()
    let fastDate: Date
    let typeId: String
    let nextDayHRV: Double
}

// MARK: - Service

@Observable
final class HealthKitService {

    var isAuthorized: Bool = false
    var hasRequestedAuth: Bool = false

    // Latest biometric snapshots
    var restingHeartRate: Double?
    var heartRateVariability: Double?
    var latestWeight: Double?

    // Fasting vs non-fasting averages (last 30 days)
    var avgHRFasting: Double?
    var avgHRNonFasting: Double?
    var avgHRVFasting: Double?
    var avgHRVNonFasting: Double?

    // 28-day trend data for the lunar biorhythm chart
    var hrvTrend: [BiometricDataPoint] = []
    var rhrTrend: [BiometricDataPoint] = []

    // Lunar sleep correlation (Purnima/Amavasya vs regular nights)
    var avgSleepSpecialNights: Double? = nil
    var avgSleepRegularNights: Double? = nil

    // Next-day HRV after recent completed fasts
    var fastRecoveryScores: [FastRecoveryScore] = []

    // Extended biometrics
    var bloodOxygen: Double?        // SpO₂ as fraction 0–1 (multiply by 100 for %)
    var respiratoryRate: Double?    // breaths/min
    var vo2Max: Double?             // mL/kg·min
    var stepCountToday: Double?     // steps
    var activeEnergyToday: Double?  // kcal

    // 90-day linear trend slopes — positive HRV = improving; negative RHR = improving
    var hrvTrendSlope: Double?      // ms per day
    var rhrTrendSlope: Double?      // bpm per day
    
    // Only create HKHealthStore when actually needed
    private var _store: HKHealthStore?
    private var store: HKHealthStore {
        if _store == nil { _store = HKHealthStore() }
        return _store!
    }
    
    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }
    
    // MARK: - Authorization
    
    @MainActor
    func requestAuthorization() async -> Bool {
        guard isAvailable else { return false }
        
        let readTypes: Set<HKObjectType> = [
            HKQuantityType(.restingHeartRate),
            HKQuantityType(.heartRateVariabilitySDNN),
            HKQuantityType(.bodyMass),
            HKCategoryType(.sleepAnalysis),
            HKQuantityType(.oxygenSaturation),
            HKQuantityType(.respiratoryRate),
            HKQuantityType(.vo2Max),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.stepCount)
        ]
        
        let writeTypes: Set<HKSampleType> = [
            HKQuantityType(.dietaryWater)
        ]
        
        do {
            try await store.requestAuthorization(toShare: writeTypes, read: readTypes)
            hasRequestedAuth = true
            isAuthorized = true
            return true
        } catch {
            hasRequestedAuth = true
            isAuthorized = false
            return false
        }
    }
    
    // MARK: - Write Fasting Session
    
    func saveFastingWater(glasses: Int, date: Date) async {
        guard isAuthorized else { return }
        let waterType = HKQuantityType(.dietaryWater)
        // 1 glass ≈ 250ml
        let quantity = HKQuantity(unit: .literUnit(with: .milli), doubleValue: Double(glasses) * 250.0)
        let sample = HKQuantitySample(type: waterType, quantity: quantity, start: date, end: date)
        
        do {
            try await store.save(sample)
        } catch {
            // Silently fail — water tracking is best-effort
        }
    }
    
    // MARK: - Read Biometrics
    
    func fetchRestingHeartRate(for date: Date) async -> Double? {
        guard isAuthorized else { return nil }
        let type = HKQuantityType(.restingHeartRate)
        return await fetchLatestQuantity(type: type, date: date, unit: HKUnit.count().unitDivided(by: .minute()))
    }
    
    func fetchHRV(for date: Date) async -> Double? {
        guard isAuthorized else { return nil }
        let type = HKQuantityType(.heartRateVariabilitySDNN)
        return await fetchLatestQuantity(type: type, date: date, unit: .secondUnit(with: .milli))
    }
    
    func fetchWeight() async -> Double? {
        guard isAuthorized else { return nil }
        let type = HKQuantityType(.bodyMass)
        return await fetchLatestQuantity(type: type, date: Date(), unit: .gramUnit(with: .kilo))
    }
    
    /// Compute average resting HR on fasting vs non-fasting days over the last 30 days.
    func computeCorrelations(fastingDates: Set<Date>) async {
        guard isAuthorized else { return }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        var fastingHRs: [Double] = []
        var nonFastingHRs: [Double] = []
        var fastingHRVs: [Double] = []
        var nonFastingHRVs: [Double] = []
        
        for dayOffset in 0..<30 {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else { continue }
            let dayStart = calendar.startOfDay(for: date)
            let isFastDay = fastingDates.contains(dayStart)
            
            if let hr = await fetchRestingHeartRate(for: date) {
                if isFastDay { fastingHRs.append(hr) } else { nonFastingHRs.append(hr) }
            }
            if let hrv = await fetchHRV(for: date) {
                if isFastDay { fastingHRVs.append(hrv) } else { nonFastingHRVs.append(hrv) }
            }
        }
        
        await MainActor.run {
            avgHRFasting = fastingHRs.isEmpty ? nil : fastingHRs.reduce(0, +) / Double(fastingHRs.count)
            avgHRNonFasting = nonFastingHRs.isEmpty ? nil : nonFastingHRs.reduce(0, +) / Double(nonFastingHRs.count)
            avgHRVFasting = fastingHRVs.isEmpty ? nil : fastingHRVs.reduce(0, +) / Double(fastingHRVs.count)
            avgHRVNonFasting = nonFastingHRVs.isEmpty ? nil : nonFastingHRVs.reduce(0, +) / Double(nonFastingHRVs.count)
        }
    }
    
    // MARK: - Trend Fetches (parallel across days)

    func fetchHRVTrend(days: Int) async -> [BiometricDataPoint] {
        guard isAuthorized else { return [] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        return await withTaskGroup(of: (Date, Double?).self) { group in
            for offset in 0..<days {
                guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
                group.addTask { [self] in (date, await self.fetchHRV(for: date)) }
            }
            var results: [BiometricDataPoint] = []
            for await (date, value) in group {
                if let v = value { results.append(BiometricDataPoint(date: date, value: v)) }
            }
            return results.sorted { $0.date < $1.date }
        }
    }

    func fetchRHRTrend(days: Int) async -> [BiometricDataPoint] {
        guard isAuthorized else { return [] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        return await withTaskGroup(of: (Date, Double?).self) { group in
            for offset in 0..<days {
                guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
                group.addTask { [self] in (date, await self.fetchRestingHeartRate(for: date)) }
            }
            var results: [BiometricDataPoint] = []
            for await (date, value) in group {
                if let v = value { results.append(BiometricDataPoint(date: date, value: v)) }
            }
            return results.sorted { $0.date < $1.date }
        }
    }

    // MARK: - Sleep

    /// Total hours asleep for the night that ended on `date` (queries 8pm prior evening → noon of date).
    func fetchSleepHours(for date: Date) async -> Double? {
        guard isAuthorized else { return nil }
        let calendar = Calendar.current
        guard let prevDay = calendar.date(byAdding: .day, value: -1, to: date),
              let windowStart = calendar.date(bySettingHour: 20, minute: 0, second: 0, of: prevDay),
              let windowEnd   = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) else {
            return nil
        }

        let sleepType = HKCategoryType(.sleepAnalysis)
        let predicate = HKQuery.predicateForSamples(withStart: windowStart, end: windowEnd, options: .strictStartDate)

        let asleepValues: Set<Int> = [
            HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue,
            HKCategoryValueSleepAnalysis.asleepCore.rawValue,
            HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
            HKCategoryValueSleepAnalysis.asleepREM.rawValue
        ]

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: sleepType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: nil
            ) { _, samples, _ in
                let totalHours = (samples ?? [])
                    .compactMap { $0 as? HKCategorySample }
                    .filter { asleepValues.contains($0.value) }
                    .reduce(0.0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
                    / 3600.0
                continuation.resume(returning: totalHours > 0 ? totalHours : nil)
            }
            store.execute(query)
        }
    }

    /// Compare sleep on Purnima/Amavasya nights vs all other nights over the last 30 days.
    func computeLunarSleepCorrelation(specialDates: [Date]) async {
        guard isAuthorized else { return }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let specialSet = Set(specialDates.map { calendar.startOfDay(for: $0) })

        var specialSleeps: [Double] = []
        var regularSleeps: [Double] = []

        await withTaskGroup(of: (Date, Double?).self) { group in
            for offset in 0..<30 {
                guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
                group.addTask { [self] in (date, await self.fetchSleepHours(for: date)) }
            }
            for await (date, hours) in group {
                guard let h = hours else { continue }
                if specialSet.contains(calendar.startOfDay(for: date)) {
                    specialSleeps.append(h)
                } else {
                    regularSleeps.append(h)
                }
            }
        }

        await MainActor.run {
            avgSleepSpecialNights = specialSleeps.isEmpty ? nil : specialSleeps.reduce(0, +) / Double(specialSleeps.count)
            avgSleepRegularNights = regularSleeps.isEmpty ? nil : regularSleeps.reduce(0, +) / Double(regularSleeps.count)
        }
    }

    // MARK: - Fast Recovery

    /// For each recently completed fast, fetch next-day HRV to measure recovery quality.
    func computeFastRecoveryScores(completedFasts: [(endDate: Date, typeId: String)]) async {
        guard isAuthorized else { return }
        var scores: [FastRecoveryScore] = []

        await withTaskGroup(of: FastRecoveryScore?.self) { group in
            for fast in completedFasts.suffix(5) {
                guard let nextDay = Calendar.current.date(byAdding: .day, value: 1, to: fast.endDate) else { continue }
                group.addTask { [self] in
                    guard let hrv = await self.fetchHRV(for: nextDay) else { return nil }
                    return FastRecoveryScore(fastDate: fast.endDate, typeId: fast.typeId, nextDayHRV: hrv)
                }
            }
            for await score in group {
                if let s = score { scores.append(s) }
            }
        }

        await MainActor.run {
            self.fastRecoveryScores = scores.sorted { $0.fastDate < $1.fastDate }
        }
    }

    // MARK: - Extended Biometrics

    func fetchBloodOxygen() async -> Double? {
        guard isAuthorized else { return nil }
        return await fetchLatestQuantity(type: HKQuantityType(.oxygenSaturation), date: Date(), unit: .percent())
    }

    func fetchRespiratoryRate() async -> Double? {
        guard isAuthorized else { return nil }
        return await fetchLatestQuantity(
            type: HKQuantityType(.respiratoryRate),
            date: Date(),
            unit: HKUnit.count().unitDivided(by: .minute())
        )
    }

    func fetchVO2Max() async -> Double? {
        guard isAuthorized else { return nil }
        let unit = HKUnit.literUnit(with: .milli)
            .unitDivided(by: HKUnit.gramUnit(with: .kilo).unitMultiplied(by: HKUnit.minute()))
        return await fetchLatestQuantity(type: HKQuantityType(.vo2Max), date: Date(), unit: unit)
    }

    func fetchStepCount(for date: Date) async -> Double? {
        guard isAuthorized else { return nil }
        return await fetchDaySum(type: HKQuantityType(.stepCount), date: date, unit: .count())
    }

    func fetchActiveEnergy(for date: Date) async -> Double? {
        guard isAuthorized else { return nil }
        return await fetchDaySum(type: HKQuantityType(.activeEnergyBurned), date: date, unit: .kilocalorie())
    }

    // MARK: - Long-term Trend Analysis

    /// Fetches 90 days of HRV and RHR, computes linear regression slopes.
    func fetchLongTermTrends() async {
        async let hrv90 = fetchHRVTrend(days: 90)
        async let rhr90 = fetchRHRTrend(days: 90)
        let (hrvData, rhrData) = await (hrv90, rhr90)
        await MainActor.run {
            hrvTrendSlope = HealthKitService.trendSlope(hrvData)
            rhrTrendSlope = HealthKitService.trendSlope(rhrData)
        }
    }

    /// Ordinary least-squares slope in value-units per day. Requires at least 7 points.
    static func trendSlope(_ points: [BiometricDataPoint]) -> Double? {
        guard points.count >= 7 else { return nil }
        let n = Double(points.count)
        let xs = points.map { $0.date.timeIntervalSince1970 / 86400.0 }
        let ys = points.map { $0.value }
        let xMean = xs.reduce(0, +) / n
        let yMean = ys.reduce(0, +) / n
        let num = zip(xs, ys).map { ($0 - xMean) * ($1 - yMean) }.reduce(0, +)
        let den = xs.map { ($0 - xMean) * ($0 - xMean) }.reduce(0, +)
        guard den > 0 else { return nil }
        return num / den
    }

    // MARK: - Private Helpers

    private func fetchDaySum(type: HKQuantityType, date: Date, unit: HKUnit) async -> Double? {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return nil }
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: endOfDay)
        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: type,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, stats, _ in
                continuation.resume(returning: stats?.sumQuantity()?.doubleValue(for: unit))
            }
            store.execute(query)
        }
    }

    private func fetchLatestQuantity(type: HKQuantityType, date: Date, unit: HKUnit) async -> Double? {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return nil }
        
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: endOfDay, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: 1, sortDescriptors: [sortDescriptor]) { _, samples, _ in
                if let sample = samples?.first as? HKQuantitySample {
                    continuation.resume(returning: sample.quantity.doubleValue(for: unit))
                } else {
                    continuation.resume(returning: nil)
                }
            }
            store.execute(query)
        }
    }
}
