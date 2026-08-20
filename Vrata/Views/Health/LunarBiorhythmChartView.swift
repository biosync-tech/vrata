import SwiftUI
import Charts

// MARK: - Lunar Biorhythm Chart

/// 28-day line chart of HRV or resting HR with Shukla/Krishna paksha background shading
/// and fasting day markers. The only chart that lets a user verify Ayurveda's
/// anabolic (Shukla) / catabolic (Krishna) claim against their own biometric data.
struct LunarBiorhythmChartView: View {

    let hrvData: [BiometricDataPoint]
    let rhrData: [BiometricDataPoint]
    let fastingDates: Set<Date>
    let todayTithi: Int    // 1–30, used to back-calculate paksha for each past date

    @State private var selectedMetric: Metric = .hrv

    // MARK: - Metric enum

    enum Metric: String, CaseIterable {
        case hrv = "HRV"
        case rhr = "Resting HR"

        var unit: String {
            switch self {
            case .hrv: return "ms"
            case .rhr: return "bpm"
            }
        }

        var color: Color {
            switch self {
            case .hrv: return AppColors.ekadashi
            case .rhr: return AppColors.error
            }
        }

        var defaultRange: ClosedRange<Double> {
            switch self {
            case .hrv: return 15...75
            case .rhr: return 45...90
            }
        }
    }

    // MARK: - Derived data

    private var displayData: [BiometricDataPoint] {
        (selectedMetric == .hrv ? hrvData : rhrData).sorted { $0.date < $1.date }
    }

    private var yRange: ClosedRange<Double> {
        guard displayData.count >= 2 else { return selectedMetric.defaultRange }
        let values = displayData.map { $0.value }
        let lo = (values.min() ?? 15) * 0.92
        let hi = (values.max() ?? 75) * 1.08
        return lo...hi
    }

    // Approximate tithi for a date by back-calculating from today's known tithi.
    // One tithi ≈ 29.53/30 = 0.9843 days. Accuracy: ±1 tithi.
    private func approximateTithi(for date: Date) -> Int {
        let daysAgo = max(0, Calendar.current.dateComponents([.day], from: date, to: Date()).day ?? 0)
        let tithisBack = Int((Double(daysAgo) / (29.53 / 30.0)).rounded())
        var t = todayTithi - (tithisBack % 30)
        while t <= 0 { t += 30 }
        return t
    }

    private func isShukla(_ date: Date) -> Bool {
        approximateTithi(for: date) <= 15
    }

    /// Compute contiguous paksha bands (start…end, shukla/krishna) for background rects.
    private var pakshaBands: [(start: Date, end: Date, isShukla: Bool)] {
        guard displayData.count >= 2 else { return [] }
        let sorted = displayData.map { $0.date }
        var bands: [(start: Date, end: Date, isShukla: Bool)] = []
        var bandStart = sorted[0]
        var bandShukla = isShukla(sorted[0])

        for i in 1..<sorted.count {
            let s = isShukla(sorted[i])
            if s != bandShukla {
                // midpoint between the last and current day as the transition boundary
                let mid = Date(timeIntervalSince1970:
                    (sorted[i - 1].timeIntervalSince1970 + sorted[i].timeIntervalSince1970) / 2)
                bands.append((start: bandStart, end: mid, isShukla: bandShukla))
                bandStart = mid
                bandShukla = s
            }
        }
        // Close the final band one day past the last data point
        let dayAfterLast = Calendar.current.date(byAdding: .day, value: 1, to: sorted.last!)!
        bands.append((start: bandStart, end: dayAfterLast, isShukla: bandShukla))
        return bands
    }

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            metricToggle
            if displayData.isEmpty {
                emptyState
            } else {
                legendRow
                chart
            }
        }
    }

    // MARK: - Metric toggle

    private var metricToggle: some View {
        HStack(spacing: 0) {
            ForEach(Metric.allCases, id: \.rawValue) { metric in
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) { selectedMetric = metric }
                } label: {
                    Text(metric.rawValue)
                        .font(.system(size: AppFontSize.xs,
                                      weight: selectedMetric == metric ? .semibold : .regular))
                        .foregroundStyle(selectedMetric == metric
                                         ? AppColors.background
                                         : AppColors.textSecondary)
                        .padding(.vertical, 6)
                        .padding(.horizontal, AppSpacing.md)
                        .background(
                            Group {
                                if selectedMetric == metric {
                                    RoundedRectangle(cornerRadius: AppRadius.md)
                                        .fill(metric.color)
                                } else {
                                    RoundedRectangle(cornerRadius: AppRadius.md)
                                        .fill(Color.clear)
                                }
                            }
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md + 2)
                .fill(AppColors.surface)
        )
    }

    // MARK: - Legend

    private var legendRow: some View {
        HStack(spacing: AppSpacing.lg) {
            legendDot(color: AppColors.gold.opacity(0.45), label: "Shukla Paksha")
            legendDot(color: AppColors.textTertiary.opacity(0.30), label: "Krishna Paksha")
            HStack(spacing: 4) {
                Circle()
                    .fill(AppColors.gold)
                    .frame(width: 6, height: 6)
                Text("Fast day")
                    .font(.system(size: 9))
                    .foregroundStyle(AppColors.textTertiary)
            }
        }
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 1)
                .fill(color)
                .frame(width: 14, height: 3)
            Text(label)
                .font(.system(size: 9))
                .foregroundStyle(AppColors.textTertiary)
        }
    }

    // MARK: - Chart

    private var chart: some View {
        let lo = yRange.lowerBound
        let hi = yRange.upperBound
        let cal = Calendar.current
        let metricColor = selectedMetric.color

        return Chart {
            // ── Background: paksha shading ─────────────────────────────────
            ForEach(pakshaBands.indices, id: \.self) { i in
                let band = pakshaBands[i]
                RectangleMark(
                    xStart: .value("", band.start),
                    xEnd:   .value("", band.end),
                    yStart: .value("", lo),
                    yEnd:   .value("", hi)
                )
                .foregroundStyle(
                    band.isShukla
                        ? AppColors.gold.opacity(0.07)
                        : Color.white.opacity(0.015)
                )
            }

            // ── Area fill under the line ───────────────────────────────────
            ForEach(displayData) { point in
                AreaMark(
                    x: .value("Date", point.date),
                    yStart: .value("", lo),
                    yEnd:   .value(selectedMetric.unit, point.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [metricColor.opacity(0.18), metricColor.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)
            }

            // ── Main line ──────────────────────────────────────────────────
            ForEach(displayData) { point in
                LineMark(
                    x: .value("Date", point.date),
                    y: .value(selectedMetric.unit, point.value)
                )
                .foregroundStyle(metricColor)
                .lineStyle(StrokeStyle(lineWidth: 2))
                .interpolationMethod(.catmullRom)
            }

            // ── Fasting day gold dots ──────────────────────────────────────
            ForEach(displayData.filter { fastingDates.contains(cal.startOfDay(for: $0.date)) }) { point in
                PointMark(
                    x: .value("Date", point.date),
                    y: .value(selectedMetric.unit, point.value)
                )
                .symbolSize(55)
                .foregroundStyle(AppColors.gold)
                .symbol(.circle)
            }
        }
        .chartYScale(domain: lo...hi)
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 7)) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                    .foregroundStyle(Color.white.opacity(0.07))
                if let date = value.as(Date.self) {
                    AxisValueLabel {
                        Text(date, format: .dateTime.month(.abbreviated).day())
                            .font(.system(size: 9))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing, values: .automatic(desiredCount: 4)) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                    .foregroundStyle(Color.white.opacity(0.07))
                if let v = value.as(Double.self) {
                    AxisValueLabel {
                        Text("\(Int(v))\(selectedMetric.unit)")
                            .font(.system(size: 9))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                }
            }
        }
        .frame(height: 155)
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: AppSpacing.sm) {
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: AppFontSize.xxl))
                .foregroundStyle(AppColors.textTertiary)
            Text("Data appears once Apple Watch syncs HRV and heart rate readings.")
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textTertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 155)
    }
}
