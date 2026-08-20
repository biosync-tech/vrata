import SwiftUI

/// Photorealistic moon using NASA SVS imagery (Lunar Reconnaissance Orbiter data).
/// Each of the 30 tithis has a dedicated high-quality image. A dynamic SwiftUI glow
/// aura surrounds the moon, scaling intensity and color with illumination percentage.
///
/// Image source: NASA Scientific Visualization Studio — Moon Phase and Libration, 2026
/// https://svs.gsfc.nasa.gov/5587/  (Public Domain)
struct MoonPhaseView: View {
    /// Tithi number 1–30 (1–15 Shukla, 16–30 Krishna). Drives image selection.
    let tithiNumber: Int
    /// Moon illumination percentage 0–100. Drives glow intensity.
    let illumination: Double
    /// Display size in points.
    let size: CGFloat
    
    private var fraction: Double { min(max(illumination / 100.0, 0), 1) }
    
    /// Glow intensity — power curve so glow ramps dramatically past 70%.
    private var glowIntensity: Double { pow(fraction, 1.8) }
    
    /// Warm gold for bright phases, cool silver for dim.
    private var glowColor: Color {
        fraction > 0.6 ? Color(hex: "#D4AF37") : Color(hex: "#C8B88A")
    }
    
    /// Asset name: "MoonPhases/moon_tithi_01" through "MoonPhases/moon_tithi_30"
    private var imageName: String {
        let clamped = min(max(tithiNumber, 1), 30)
        return "MoonPhases/moon_tithi_\(String(format: "%02d", clamped))"
    }
    
    var body: some View {
        ZStack {
            // Layer 1: Outer atmospheric haze (visible on bright phases)
            if glowIntensity > 0.15 {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                glowColor.opacity(0.06 * glowIntensity),
                                glowColor.opacity(0.02 * glowIntensity),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: size * 0.42,
                            endRadius: size * 0.95
                        )
                    )
                    .frame(width: size * 2.0, height: size * 2.0)
            }
            
            // Layer 2: Inner glow aura
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            glowColor.opacity(0.16 * glowIntensity),
                            glowColor.opacity(0.07 * glowIntensity),
                            glowColor.opacity(0.015 * glowIntensity),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: size * 0.22,
                        endRadius: size * 0.68
                    )
                )
                .frame(width: size * 1.5, height: size * 1.5)
            
            // Layer 3: NASA moon image — scaled to fill, clipped to circle
            // The NASA frames have a black border around the moon disc,
            // so we scale up ~14% to ensure the lunar surface fills the clip area.
            Image(imageName)
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fill)
                .frame(width: size * 1.14, height: size * 1.14)
                .clipShape(Circle())
                .frame(width: size, height: size)
            
            // Layer 4: Subtle rim light on the bright limb
            Circle()
                .stroke(
                    AngularGradient(
                        stops: rimStops,
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    lineWidth: size * 0.007
                )
                .frame(width: size, height: size)
        }
    }
    
    // MARK: - Rim light
    
    private var isWaxing: Bool { tithiNumber <= 15 }
    
    private var rimStops: [Gradient.Stop] {
        let peak = fraction * 0.18
        let low = fraction * 0.04
        if isWaxing {
            return [
                .init(color: Color.white.opacity(low), location: 0),
                .init(color: .clear, location: 0.15),
                .init(color: .clear, location: 0.35),
                .init(color: Color.white.opacity(peak), location: 0.55),
                .init(color: Color.white.opacity(peak), location: 0.75),
                .init(color: Color.white.opacity(low), location: 1.0),
            ]
        } else {
            return [
                .init(color: Color.white.opacity(low), location: 0),
                .init(color: Color.white.opacity(peak), location: 0.2),
                .init(color: Color.white.opacity(peak), location: 0.45),
                .init(color: .clear, location: 0.65),
                .init(color: .clear, location: 0.85),
                .init(color: Color.white.opacity(low), location: 1.0),
            ]
        }
    }
}

// MARK: - Small inline moon for lists
struct MoonIconView: View {
    let tithiNumber: Int
    let illumination: Double
    let size: CGFloat
    
    var body: some View {
        MoonPhaseView(
            tithiNumber: tithiNumber,
            illumination: illumination,
            size: size
        )
    }
}

#Preview {
    ZStack {
        AppColors.background.ignoresSafeArea()
        ScrollView {
            VStack(spacing: 24) {
                Text("SHUKLA (Waxing)").font(.caption).foregroundStyle(.gray)
                LazyVGrid(columns: [
                    GridItem(.flexible()), GridItem(.flexible()),
                    GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(1...15, id: \.self) { t in
                        VStack(spacing: 4) {
                            MoonPhaseView(tithiNumber: t, illumination: Double(t) / 15.0 * 100.0, size: 60)
                            Text("T\(t)")
                                .font(.system(size: 9))
                                .foregroundStyle(.gray)
                        }
                    }
                }
                
                Text("KRISHNA (Waning)").font(.caption).foregroundStyle(.gray)
                LazyVGrid(columns: [
                    GridItem(.flexible()), GridItem(.flexible()),
                    GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(16...30, id: \.self) { t in
                        VStack(spacing: 4) {
                            MoonPhaseView(tithiNumber: t, illumination: Double(30 - t) / 15.0 * 100.0, size: 60)
                            Text("T\(t)")
                                .font(.system(size: 9))
                                .foregroundStyle(.gray)
                        }
                    }
                }
            }
            .padding()
        }
    }
}
