//
//  LunarBirthdayView.swift
//  Vrata
//
//  Reveals the user's Janma Tithi (birth lunar day) and Janma Nakshatra
//  (birth star), then shows the next dates those sacred moments recur.
//

import SwiftUI

struct LunarBirthdayView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    // Persisted as TimeInterval. 0 = not yet configured.
    @AppStorage("vrata_janma_birth_date") private var birthDateInterval: Double = 0

    @State private var birthData: LunarBirthdayCalculator.BirthLunarData? = nil
    @State private var birthdayResult: LunarBirthdayCalculator.BirthdayResult? = nil
    @State private var isComputing = false
    // Default picker: January 1, 1988 — reasonable for the target demographic
    @State private var pickerDate: Date = {
        var comps = DateComponents()
        comps.year = 1988; comps.month = 1; comps.day = 1
        return Calendar.current.date(from: comps) ?? Date()
    }()
    @State private var showChangePicker = false

    private var birthDate: Date? {
        birthDateInterval > 0 ? Date(timeIntervalSince1970: birthDateInterval) : nil
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()
                if birthDate != nil { mainContent } else { setupContent }
            }
            .navigationTitle("Janma Tithi")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppColors.gold)
                        .fontWeight(.semibold)
                }
            }
        }
        .task(id: birthDateInterval) { await computeLunarBirthday() }
        .sheet(isPresented: $showChangePicker) { changeDateSheet }
    }

    // MARK: - Setup (no birth date configured)

    private var setupContent: some View {
        VStack(spacing: AppSpacing.xxl) {
            Spacer()

            ZStack {
                Circle()
                    .fill(AppColors.gold.opacity(0.08))
                    .frame(width: 120, height: 120)
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(AppColors.gold)
            }

            VStack(spacing: AppSpacing.sm) {
                Text("Your Lunar Birthday")
                    .font(.serifHeading(AppFontSize.xxl))
                    .foregroundStyle(AppColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("In Hindu tradition, your true birthday is the sacred lunar day and star you were born under — not the Gregorian date. Enter your birth date to discover them.")
                    .font(.system(size: AppFontSize.sm))
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppSpacing.sm)
            }

            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                Text("Your Birth Date")
                    .font(.system(size: AppFontSize.xs, weight: .semibold))
                    .foregroundStyle(AppColors.textSecondary)
                    .textCase(.uppercase)
                    .tracking(0.5)

                DatePicker("", selection: $pickerDate, in: ...Date(), displayedComponents: .date)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .colorScheme(.dark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.sm)
            }
            .padding(AppSpacing.lg)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(AppColors.surface)
                    .overlay(RoundedRectangle(cornerRadius: AppRadius.lg).stroke(AppColors.surfaceBorder, lineWidth: 1))
            )

            Button(action: { saveBirthDate(pickerDate) }) {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "sparkles")
                    Text("Reveal My Lunar Birthday").fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppColors.gold)
                .foregroundStyle(.black)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
            }

            Spacer()
        }
        .padding(.horizontal, AppSpacing.xxl)
    }

    // MARK: - Main Content

    private var mainContent: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xxl) {
                birthDateRow
                identitySection
                nextCelebrationsSection
                aboutSection
            }
            .padding(.horizontal, AppSpacing.xxl)
            .padding(.top, AppSpacing.md)
            .padding(.bottom, AppSpacing.huge)
        }
    }

    // MARK: - Birth Date Row

    private var birthDateRow: some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: "calendar.circle.fill")
                .font(.system(size: 18))
                .foregroundStyle(AppColors.gold)

            if let date = birthDate {
                Text(date.formatted(.dateTime.day().month(.wide).year()))
                    .font(.system(size: AppFontSize.base, weight: .medium))
                    .foregroundStyle(AppColors.textPrimary)
            }
            Spacer()

            Button("Change") {
                if let date = birthDate { pickerDate = date }
                showChangePicker = true
            }
            .font(.system(size: AppFontSize.sm, weight: .semibold))
            .foregroundStyle(AppColors.gold)
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.md)
        .background(surfaceCard())
    }

    // MARK: - Identity Section

    private var identitySection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Your Lunar Identity")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)

            if isComputing && birthData == nil {
                HStack(spacing: AppSpacing.md) { skeletonCard(); skeletonCard() }
            } else if let data = birthData {
                HStack(spacing: AppSpacing.md) {
                    // Janma Tithi card
                    identityCard(
                        icon: "moon.circle.fill",
                        color: AppColors.ekadashi,
                        label: "Janma Tithi",
                        primary: data.tithiName,
                        line2: "\(data.paksha) Paksha · Day \(data.pakshaDay)",
                        line3: moonPhaseLabel(illumination: data.moonIllumination, tithiNumber: data.tithiNumber)
                    )
                    // Janma Nakshatra card
                    identityCard(
                        icon: "star.circle.fill",
                        color: AppColors.purnima,
                        label: "Janma Nakshatra",
                        primary: data.nakshatraName,
                        line2: "Ruled by \(data.nakshatraDeity)",
                        line3: "Star \(data.nakshatraIndex + 1) of 27"
                    )
                }
                hinduMonthRow(data.hinduMonth.displayName)
            }
        }
    }

    private func identityCard(
        icon: String,
        color: Color,
        label: String,
        primary: String,
        line2: String,
        line3: String
    ) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 11))
                    .foregroundStyle(color)
                Text(label)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(AppColors.textSecondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
            }
            Text(primary)
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)
            Text(line2)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)
            Text(line3)
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .stroke(color.opacity(0.35), lineWidth: 1)
        )
    }

    /// Human-readable moon phase using both illumination and paksha direction.
    private func moonPhaseLabel(illumination: Double, tithiNumber: Int) -> String {
        let pct = Int(illumination)
        if illumination < 3  { return "🌑 New Moon (\(pct)%)" }
        if illumination > 97 { return "🌕 Full Moon (\(pct)%)" }
        let isWaxing = tithiNumber <= 15  // Shukla Paksha
        if isWaxing {
            if illumination < 45 { return "🌒 Waxing Crescent (\(pct)%)" }
            if illumination < 55 { return "🌓 First Quarter (\(pct)%)" }
            return "🌔 Waxing Gibbous (\(pct)%)"
        } else {
            if illumination >= 55 { return "🌖 Waning Gibbous (\(pct)%)" }
            if illumination >= 45 { return "🌗 Last Quarter (\(pct)%)" }
            return "🌘 Waning Crescent (\(pct)%)"
        }
    }

    private func hinduMonthRow(_ monthName: String) -> some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 18))
                .foregroundStyle(AppColors.gold)
            VStack(alignment: .leading, spacing: 1) {
                Text("Hindu Birth Month")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(AppColors.textSecondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
                Text(monthName)
                    .font(.system(size: AppFontSize.lg, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
            }
            Spacer()
            Text("Amanta")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(AppColors.textTertiary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(AppColors.surfaceHighlight))
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surface)
                .overlay(RoundedRectangle(cornerRadius: AppRadius.lg).stroke(AppColors.gold.opacity(0.2), lineWidth: 1))
        )
    }

    private func skeletonCard() -> some View {
        RoundedRectangle(cornerRadius: AppRadius.lg)
            .fill(AppColors.surfaceHighlight)
            .frame(maxWidth: .infinity, minHeight: 120)
    }

    // MARK: - Next Celebrations Section

    private var nextCelebrationsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Next Celebrations")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)

            if isComputing && birthdayResult == nil {
                // Loading state
                HStack(spacing: AppSpacing.md) {
                    ProgressView().tint(AppColors.gold)
                    Text("Scanning the lunar calendar…")
                        .font(.system(size: AppFontSize.sm))
                        .foregroundStyle(AppColors.textSecondary)
                }
                .padding(AppSpacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(surfaceCard())

            } else if let result = birthdayResult, let data = birthData {
                // Tithi Birthday
                if let date = result.tithiBirthday {
                    birthdayCard(
                        icon: "moon.circle.fill",
                        color: AppColors.ekadashi,
                        title: "Tithi Birthday",
                        subtitle: "\(data.paksha) \(data.tithiName) in \(data.hinduMonth.displayName)",
                        note: result.tithiIsApproximate
                            ? "Birth tithi is kshaya (skipped) this year — showing adjacent tithi"
                            : nil,
                        date: date,
                        tradition: tithiBirthdayLabel
                    )
                } else {
                    notFoundCard(
                        icon: "moon.circle.fill",
                        color: AppColors.ekadashi,
                        title: "Tithi Birthday",
                        message: "Could not find \(data.paksha) \(data.tithiName) in \(data.hinduMonth.displayName) within the next year. This may occur in a year with Adhika Maas."
                    )
                }

                // Annual Nakshatra Birthday
                if let date = result.annualNakshatraBirthday {
                    birthdayCard(
                        icon: "star.circle.fill",
                        color: AppColors.purnima,
                        title: "Nakshatra Birthday",
                        subtitle: "Moon enters \(data.nakshatraName) in \(data.hinduMonth.displayName)",
                        note: nil,
                        date: date,
                        tradition: nakshatraBirthdayLabel
                    )
                } else {
                    notFoundCard(
                        icon: "star.circle.fill",
                        color: AppColors.purnima,
                        title: "Nakshatra Birthday",
                        message: "Could not find Moon in \(data.nakshatraName) during \(data.hinduMonth.displayName) this year."
                    )
                }
            }
        }
    }

    private func birthdayCard(
        icon: String,
        color: Color,
        title: String,
        subtitle: String,
        note: String?,
        date: Date,
        tradition: String
    ) -> some View {
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: date)
        ).day ?? 0

        return VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: icon).foregroundStyle(color)
                    Text(title)
                        .font(.system(size: AppFontSize.sm, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                }
                Spacer()
                daysBadge(days)
            }

            Text(date.formatted(.dateTime.weekday(.wide).day().month(.wide).year()))
                .font(.serifHeading(AppFontSize.xxl))
                .foregroundStyle(AppColors.textPrimary)

            Text(subtitle)
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)

            // Kshaya / approximation note
            if let note {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(AppColors.warning)
                    Text(note)
                        .font(.system(size: 10))
                        .foregroundStyle(AppColors.warning)
                }
            }

            Divider().background(AppColors.surfaceBorder)

            HStack(spacing: AppSpacing.xs) {
                Image(systemName: "globe.asia.australia.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.textTertiary)
                Text(tradition)
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.textTertiary)
            }
        }
        .padding(AppSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surface)
                .overlay(RoundedRectangle(cornerRadius: AppRadius.lg).stroke(color.opacity(0.25), lineWidth: 1))
        )
    }

    private func notFoundCard(icon: String, color: Color, title: String, message: String) -> some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(color.opacity(0.4))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: AppFontSize.sm, weight: .semibold))
                    .foregroundStyle(AppColors.textSecondary)
                Text(message)
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textTertiary)
            }
        }
        .padding(AppSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surface)
                .overlay(RoundedRectangle(cornerRadius: AppRadius.lg).stroke(AppColors.surfaceBorder, lineWidth: 1))
        )
    }

    private func daysBadge(_ days: Int) -> some View {
        let isClose = days <= 7
        return Text(days == 0 ? "Today!" : "In \(days) day\(days == 1 ? "" : "s")")
            .font(.system(size: AppFontSize.xs, weight: .bold))
            .foregroundStyle(isClose ? AppColors.success : AppColors.gold)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(isClose ? AppColors.success.opacity(0.12) : AppColors.gold.opacity(0.12)))
    }

    // MARK: - About Section

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: "info.circle.fill").foregroundStyle(AppColors.textTertiary)
                Text("About Lunar Birthdays")
                    .font(.system(size: AppFontSize.sm, weight: .semibold))
                    .foregroundStyle(AppColors.textSecondary)
            }
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                aboutRow(
                    title: "Tithi Birthday — Tithi Janmadin",
                    body: "North Indian tradition. Celebrates the same lunar day (tithi) in the same Hindu month each year. The tithi follows the Moon–Sun elongation angle, so it shifts on the Gregorian calendar every year."
                )
                Divider().background(AppColors.surfaceBorder)
                aboutRow(
                    title: "Nakshatra Birthday — Janma Nakshatra Dinotsavam",
                    body: "South Indian tradition (Telugu, Kannada, Tamil, Malayalam). Celebrates when the Moon enters your birth star during your birth Hindu month. The Moon visits each of the 27 nakshatras roughly once every 27 days."
                )
                Divider().background(AppColors.surfaceBorder)
                Text("Calculated using India's geographic center & Lahiri ayanamsa (Drik Panchang standard). Kshaya (skipped) tithis are handled with an adjacent-tithi fallback.")
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.textTertiary)
            }
        }
        .padding(AppSpacing.lg)
        .background(surfaceCard())
    }

    private func aboutRow(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: AppFontSize.xs, weight: .semibold))
                .foregroundStyle(AppColors.textSecondary)
            Text(body)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)
        }
    }

    // MARK: - Change Date Sheet

    private var changeDateSheet: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()
                VStack(spacing: AppSpacing.xxl) {
                    DatePicker("", selection: $pickerDate, in: ...Date(), displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .colorScheme(.dark)
                        .tint(AppColors.gold)
                    Spacer()
                }
                .padding(AppSpacing.xl)
            }
            .navigationTitle("Change Birth Date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { showChangePicker = false }
                        .foregroundStyle(AppColors.textSecondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") { saveBirthDate(pickerDate); showChangePicker = false }
                        .fontWeight(.semibold)
                        .foregroundStyle(AppColors.gold)
                }
            }
        }
        .presentationDetents([.large])
    }

    // MARK: - Regional Tradition Labels

    private var tithiBirthdayLabel: String {
        switch appState.selectedRegion {
        case .southIndia:            return "Janma Tithi Dinotsavam (Telugu/Kannada)"
        case .tamilNadu:             return "Pirappu Naal (Tamil)"
        case .kerala:                return "Janma Tithi (Malayalam)"
        case .maharashtraGujarat:    return "Tithi Waadhdiws (Marathi/Gujarati)"
        case .bengalEast:            return "Tithi Utsav (Bengali)"
        case .northIndia, .panIndia: return "Tithi Janmadin (North Indian)"
        }
    }

    private var nakshatraBirthdayLabel: String {
        switch appState.selectedRegion {
        case .southIndia:            return "Janma Nakshatra Dinotsavam (Telugu/Kannada)"
        case .tamilNadu:             return "Pirappu Natchathiram (Tamil)"
        case .kerala:                return "Janma Nakshatra (Malayalam)"
        case .maharashtraGujarat:    return "Nakshatra Waadhdiws (Marathi)"
        case .bengalEast:            return "Janma Nakshatra (Bengali)"
        case .northIndia, .panIndia: return "Janma Nakshatra (Sanskrit)"
        }
    }

    // MARK: - Helpers

    /// Reusable dark surface card background.
    private func surfaceCard() -> some View {
        RoundedRectangle(cornerRadius: AppRadius.lg)
            .fill(AppColors.surface)
            .overlay(RoundedRectangle(cornerRadius: AppRadius.lg).stroke(AppColors.surfaceBorder, lineWidth: 1))
    }

    private func saveBirthDate(_ date: Date) {
        birthDateInterval = date.timeIntervalSince1970
    }

    private func computeLunarBirthday() async {
        guard birthDateInterval > 0 else { return }

        isComputing = true
        birthData = nil
        birthdayResult = nil

        let date = Date(timeIntervalSince1970: birthDateInterval)
        let lat = appState.locationManager.latitude
        let lon = appState.locationManager.longitude

        // Both scans run off the main thread — tithi scan is 400 days × sunrise calc
        let (data, result) = await Task.detached(priority: .userInitiated) {
            let d = LunarBirthdayCalculator.computeBirthData(birthDate: date)
            let r = LunarBirthdayCalculator.findNextBirthdays(
                birthData: d,
                latitude: lat,
                longitude: lon
            )
            return (d, r)
        }.value

        birthData = data
        birthdayResult = result
        isComputing = false
    }
}
