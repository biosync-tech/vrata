import SwiftUI

struct ProgressRing: View {
    let progress: Double
    let lineWidth: CGFloat
    let size: CGFloat
    let gradientColors: [Color]
    var trackColor: Color
    
    init(
        progress: Double,
        lineWidth: CGFloat = 8,
        size: CGFloat = 200,
        gradientColors: [Color] = [AppColors.gold, AppColors.goldLight],
        trackColor: Color = AppColors.gold.opacity(0.18)
    ) {
        self.progress = progress
        self.lineWidth = lineWidth
        self.size = size
        self.gradientColors = gradientColors
        self.trackColor = trackColor
    }
    
    private var clampedProgress: CGFloat {
        CGFloat(min(max(progress, 0), 1.0))
    }
    
    var body: some View {
        ZStack {
            // Background track — full circle
            Circle()
                .stroke(trackColor, lineWidth: lineWidth)
                .frame(width: size, height: size)
            
            // Progress arc — solid or two-stop gradient along the arc
            Circle()
                .trim(from: 0, to: clampedProgress)
                .stroke(
                    LinearGradient(
                        colors: gradientColors,
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.5), value: progress)
        }
    }
}

#Preview {
    ZStack {
        AppColors.background.ignoresSafeArea()
        VStack(spacing: 30) {
            // Shukla Panchami — ~33%
            ProgressRing(progress: 5.0 / 15.0, lineWidth: 5, size: 130,
                         gradientColors: [AppColors.gold, AppColors.goldLight])
            // Krishna mid — ~50% draining
            ProgressRing(progress: 0.5, lineWidth: 5, size: 130,
                         gradientColors: [Color(hex: "#8E8E93"), Color(hex: "#636366")],
                         trackColor: Color(hex: "#8E8E93").opacity(0.18))
        }
    }
}
