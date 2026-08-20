import SwiftUI

struct VidyaView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTopic: VidyaTopic? = nil
    @State private var showPremium = false

    private var todaysEntry: VidyaEntry {
        VidyaEntry.forTithi(appState.tithiData.tithiNumber)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    // Today's wisdom — hero card
                    todayCard

                    // Topic filter chips (premium)
                    if appState.isPremium {
                        topicFilter
                        wisdomLibrary
                    } else {
                        premiumTeaser
                    }
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .navigationTitle("Daily Wisdom")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppColors.gold)
                }
            }
            .sheet(isPresented: $showPremium) { PremiumView() }
        }
    }

    // MARK: - Today's Card

    private var todayCard: some View {
        VStack(spacing: AppSpacing.lg) {
            // Topic badge
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: todaysEntry.topic.icon)
                        .font(.system(size: 10))
                    Text(todaysEntry.topic.rawValue)
                        .font(.system(size: AppFontSize.xs, weight: .semibold))
                }
                .foregroundStyle(AppColors.gold)
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(AppColors.gold.opacity(0.12))
                )

                Spacer()

                Text(appState.tithiData.tithiName)
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textTertiary)
            }

            // Sanskrit
            Text(todaysEntry.sanskrit)
                .font(.serifHeading(AppFontSize.sm).italic())
                .foregroundStyle(AppColors.gold)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .frame(maxWidth: .infinity)

            // Translation
            Text(todaysEntry.translation)
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            // Source
            Text("— \(todaysEntry.source)")
                .font(.system(size: AppFontSize.xs).italic())
                .foregroundStyle(AppColors.textTertiary)

            // Divider
            Rectangle()
                .fill(AppColors.surfaceBorder)
                .frame(height: 0.5)
                .padding(.horizontal, AppSpacing.xxl)

            // Practice of the day
            HStack(alignment: .top, spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(AppColors.gold.opacity(0.12))
                        .frame(width: 32, height: 32)
                    Image(systemName: "hands.sparkles")
                        .font(.system(size: 13))
                        .foregroundStyle(AppColors.gold)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("Today's Practice")
                        .font(.system(size: AppFontSize.xs, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text(todaysEntry.practice)
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(AppSpacing.xl)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.xl))
        .shimmerBorder(cornerRadius: AppRadius.xl)
    }

    // MARK: - Topic Filter

    private var topicFilter: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Explore by Topic")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.sm) {
                    topicChip(label: "All", topic: nil)
                    ForEach(VidyaTopic.allCases, id: \.self) { topic in
                        topicChip(label: topic.rawValue, topic: topic)
                    }
                }
            }
        }
    }

    private func topicChip(label: String, topic: VidyaTopic?) -> some View {
        let isSelected = selectedTopic == topic
        return Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTopic = topic
            }
        }) {
            Text(label)
                .font(.system(size: AppFontSize.xs, weight: isSelected ? .bold : .medium))
                .foregroundStyle(isSelected ? AppColors.background : AppColors.textSecondary)
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(isSelected ? AppColors.gold : AppColors.surfaceHighlight)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Wisdom Library (Premium)

    private var filteredEntries: [VidyaEntry] {
        if let topic = selectedTopic {
            return VidyaEntry.allEntries.filter { $0.topic == topic }
        }
        return VidyaEntry.allEntries
    }

    private var wisdomLibrary: some View {
        LazyVStack(spacing: AppSpacing.md) {
            ForEach(filteredEntries) { entry in
                libraryRow(entry)
            }
        }
    }

    private func libraryRow(_ entry: VidyaEntry) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: entry.topic.icon)
                        .font(.system(size: 9))
                    Text(entry.topic.rawValue)
                        .font(.system(size: 10, weight: .medium))
                }
                .foregroundStyle(AppColors.gold.opacity(0.8))

                Spacer()

                Text(entry.source)
                    .font(.system(size: 9).italic())
                    .foregroundStyle(AppColors.textTertiary)
            }

            Text(entry.translation)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textPrimary)
                .lineLimit(2)

            Text(entry.practice)
                .font(.system(size: 11))
                .foregroundStyle(AppColors.textSecondary)
                .lineLimit(1)
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
    }

    // MARK: - Premium Teaser

    private var premiumTeaser: some View {
        VStack(spacing: AppSpacing.lg) {
            Text("30 Teachings")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)

            Text("Unlock the full library — one shloka for every tithi of the lunar month, with practical wisdom from the Gita, Upanishads, and Yoga Sutras.")
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)

            // Preview: show 2 locked rows
            ForEach(0..<2) { i in
                HStack(spacing: AppSpacing.md) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(AppColors.gold.opacity(0.5))
                    VStack(alignment: .leading, spacing: 2) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(AppColors.surfaceHighlight)
                            .frame(width: i == 0 ? 180 : 140, height: 10)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(AppColors.surfaceHighlight)
                            .frame(width: i == 0 ? 120 : 160, height: 8)
                    }
                    Spacer()
                }
                .padding(AppSpacing.lg)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .fill(AppColors.surface)
                )
            }

            Button(action: { showPremium = true }) {
                Text("Unlock All Wisdom")
                    .font(.system(size: AppFontSize.base, weight: .semibold))
                    .foregroundStyle(AppColors.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .fill(AppColors.gold)
                    )
            }
        }
        .padding(AppSpacing.xl)
    }
}

#Preview {
    VidyaView()
        .environment(AppState())
}
