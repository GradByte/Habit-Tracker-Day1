import SwiftUI

struct SplashView: View {
    @State private var flameScale: CGFloat = 1.0
    @State private var flameShadowRadius: CGFloat = 20
    @State private var titleOpacity: Double = 0
    @State private var taglineOpacity: Double = 0
    @State private var titleOffset: CGFloat = 20

    private let backgroundColor = Color(hex: "0A0A0F") ?? .black

    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()

            // Particle layer
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    let centerX = size.width / 2
                    let centerY = size.height / 2 - 80

                    for i in 0..<24 {
                        let fi = Double(i)
                        let angle = fi * (.pi * 2 / 24) + t * 0.6
                        let baseRadius = 90.0 + 18.0 * sin(t * 1.8 + fi * 0.7)
                        let x = centerX + cos(angle) * baseRadius
                        let y = centerY + sin(angle) * baseRadius * 0.55
                        let size2 = 2.0 + 2.5 * abs(sin(t * 2.5 + fi * 0.8))
                        let opacity = 0.2 + 0.6 * abs(sin(t * 1.5 + fi * 0.4))

                        let particleRect = CGRect(
                            x: x - size2 / 2,
                            y: y - size2 / 2,
                            width: size2,
                            height: size2
                        )
                        var sparkleContext = context
                        sparkleContext.opacity = opacity
                        sparkleContext.fill(Path(ellipseIn: particleRect), with: .color(.orange))
                    }

                    for i in 0..<12 {
                        let fi = Double(i)
                        let angle = fi * (.pi * 2 / 12) + t * 0.35 + 1.0
                        let baseRadius = 130.0 + 25.0 * sin(t * 1.2 + fi * 1.1)
                        let x = centerX + cos(angle) * baseRadius
                        let y = centerY + sin(angle) * baseRadius * 0.5
                        let size2 = 1.5 + 1.5 * abs(sin(t * 3 + fi * 1.2))
                        let opacity = 0.1 + 0.35 * abs(sin(t * 2 + fi * 0.6))

                        let particleRect = CGRect(
                            x: x - size2 / 2,
                            y: y - size2 / 2,
                            width: size2,
                            height: size2
                        )
                        var sparkleContext = context
                        sparkleContext.opacity = opacity
                        sparkleContext.fill(Path(ellipseIn: particleRect), with: .color(Color(hex: "FF9F1C") ?? .yellow))
                    }
                }
            }

            VStack(spacing: 0) {
                Spacer()

                // Flame
                ZStack {
                    // Glow rings
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.orange.opacity(0.25),
                                    Color.orange.opacity(0.08),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 20,
                                endRadius: 90
                            )
                        )
                        .frame(width: 180, height: 180)
                        .scaleEffect(flameScale * 1.05)

                    Image(systemName: "flame.fill")
                        .font(.system(size: 100))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "FF6B35") ?? .orange, Color(hex: "FFD93D") ?? .yellow],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .shadow(color: Color.orange.opacity(0.8), radius: flameShadowRadius)
                        .shadow(color: Color(hex: "FF6B35")?.opacity(0.4) ?? .orange.opacity(0.4), radius: flameShadowRadius * 2)
                        .scaleEffect(flameScale)
                }

                Spacer().frame(height: 36)

                // App name
                Text("Habit Tracker")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color(hex: "DDDDDD") ?? .white],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .opacity(titleOpacity)
                    .offset(y: titleOffset)

                Spacer().frame(height: 12)

                // Tagline
                Text("Build the life you want, one day at a time.")
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .opacity(taglineOpacity)
                    .offset(y: titleOffset)

                Spacer()
            }
        }
        .onAppear {
            withAnimation(
                .easeInOut(duration: 1.4)
                .repeatForever(autoreverses: true)
            ) {
                flameScale = 1.12
                flameShadowRadius = 35
            }

            withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.4)) {
                titleOpacity = 1
                titleOffset = 0
            }

            withAnimation(.easeInOut(duration: 0.8).delay(0.8)) {
                taglineOpacity = 1
            }
        }
    }
}

#Preview {
    SplashView()
}
