import SwiftUI

/// Full-screen celebration shown when the user reaches a new Sadhana level.
struct LevelUpOverlayView: View {
    let newLevel: Int
    let newLevelName: String
    let newLevelSubtitle: String
    let onDismiss: () -> Void

    @State private var scale: Double = 0.6
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            // Dim backdrop
            Color.black.opacity(0.65)
                .ignoresSafeArea()
                .onTapGesture { dismiss() }

            VStack(spacing: AppSpacing.xxl) {
                Spacer()

                // Glow ring + level badge
                ZStack {
                    Circle()
                        .fill(AppColors.gold.opacity(0.08))
                        .frame(width: 180, height: 180)
                        .blur(radius: 20)

                    Circle()
                        .strokeBorder(
                            AngularGradient(
                                gradient: Gradient(colors: [AppColors.gold, AppColors.goldLight, AppColors.gold]),
                                center: .center
                            ),
                            lineWidth: 3
                        )
                        .frame(width: 140, height: 140)

                    VStack(spacing: 4) {
                        Text("Lv\(newLevel)")
                            .font(.system(size: AppFontSize.xs, weight: .bold))
                            .foregroundStyle(AppColors.gold)
                        Text(newLevelName)
                            .font(.serifHeading(AppFontSize.xl))
                            .foregroundStyle(AppColors.textPrimary)
                            .multilineTextAlignment(.center)
                    }
                }

                VStack(spacing: AppSpacing.sm) {
                    Text("New Level Reached")
                        .font(.system(size: AppFontSize.xs, weight: .semibold))
                        .foregroundStyle(AppColors.gold)
                        .tracking(2)
                        .textCase(.uppercase)

                    Text(newLevelSubtitle)
                        .font(.system(size: AppFontSize.base))
                        .foregroundStyle(AppColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AppSpacing.huge)
                }

                // Particle dots — simple animated stars
                ParticleField()
                    .frame(height: 60)

                Spacer()

                Button(action: dismiss) {
                    Text("Onward, \(newLevelName)!")
                        .font(.system(size: AppFontSize.base, weight: .bold))
                        .foregroundStyle(AppColors.background)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppSpacing.lg)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.lg)
                                .fill(AppColors.gold)
                        )
                }
                .padding(.horizontal, AppSpacing.xxl)
                .padding(.bottom, AppSpacing.huge)
            }
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }

    private func dismiss() {
        withAnimation(.easeOut(duration: 0.25)) {
            opacity = 0
            scale = 0.8
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { onDismiss() }
    }
}

// Simple decorative particle row
private struct ParticleField: View {
    @State private var animate = false

    private let items: [(offset: CGFloat, delay: Double, size: CGFloat)] = [
        (-120, 0.0, 4), (-80, 0.1, 3), (-40, 0.2, 5),
        (0, 0.05, 4), (40, 0.15, 3), (80, 0.0, 5), (120, 0.1, 4)
    ]

    var body: some View {
        ZStack {
            ForEach(items.indices, id: \.self) { i in
                let item = items[i]
                Circle()
                    .fill(AppColors.gold.opacity(animate ? 0.9 : 0.2))
                    .frame(width: item.size, height: item.size)
                    .offset(x: item.offset, y: animate ? -12 : 12)
                    .animation(
                        .easeInOut(duration: 1.2)
                            .repeatForever(autoreverses: true)
                            .delay(item.delay),
                        value: animate
                    )
            }
        }
        .onAppear { animate = true }
    }
}
