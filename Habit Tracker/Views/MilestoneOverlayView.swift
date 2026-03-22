import SwiftUI

struct ConfettiParticleData {
    let color: Color
    let startX: Double
    let speed: Double
    let wobbleFreq: Double
    let wobbleAmp: Double
    let rotationSpeed: Double
    let size: Double
    let startDelay: Double
}

struct MilestoneOverlayView: View {
    let milestone: Int
    let habitName: String
    let emoji: String
    let onDismiss: () -> Void

    @State private var appeared = false
    @State private var startDate = Date()
    @State private var badgeScale: CGFloat = 0.3
    @State private var badgeOpacity: Double = 0

    private let particles: [ConfettiParticleData] = (0..<90).map { _ in
        ConfettiParticleData(
            color: [Color.red, .orange, .yellow, .green, .blue, .purple, .pink, .cyan, .mint]
                .randomElement()!,
            startX: Double.random(in: 0...UIScreen.main.bounds.width),
            speed: Double.random(in: 120...320),
            wobbleFreq: Double.random(in: 1.0...3.5),
            wobbleAmp: Double.random(in: 10...35),
            rotationSpeed: Double.random(in: 80...360),
            size: Double.random(in: 7...14),
            startDelay: Double.random(in: 0...1.5)
        )
    }

    private var milestoneTitle: String {
        switch milestone {
        case 7:   return "One Week Streak!"
        case 14:  return "Two Weeks Strong!"
        case 30:  return "30 Days Unstoppable!"
        case 50:  return "50 Day Legend!"
        case 100: return "100 Days Champion!"
        default:  return "\(milestone) Day Streak!"
        }
    }

    private var milestoneSubtitle: String {
        switch milestone {
        case 7:   return "You've built your first week. Keep it going!"
        case 14:  return "Two solid weeks. You're forming a real habit."
        case 30:  return "A full month of dedication. Truly inspiring."
        case 50:  return "Half a hundred days. You're unstoppable."
        case 100: return "100 days. You've changed your life."
        default:  return "Amazing consistency. Keep going!"
        }
    }

    private var milestoneGradient: LinearGradient {
        switch milestone {
        case 7:
            return LinearGradient(colors: [.orange, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 14:
            return LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 30:
            return LinearGradient(colors: [.purple, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 50:
            return LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 100:
            return LinearGradient(colors: [Color(hex: "FFD700") ?? .yellow, .orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing)
        default:
            return LinearGradient(colors: [.orange, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.75)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            // Confetti
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    let elapsed = timeline.date.timeIntervalSince(startDate)
                    for particle in particles {
                        let t = max(0, elapsed - particle.startDelay)
                        let totalDist = size.height + 100
                        let rawY = (t * particle.speed).truncatingRemainder(dividingBy: totalDist) - 50
                        let x = particle.startX + sin(t * particle.wobbleFreq) * particle.wobbleAmp
                        let rotation = t * particle.rotationSpeed * .pi / 180
                        let halfW = particle.size / 2
                        let halfH = particle.size

                        context.drawLayer { ctx in
                            ctx.transform = CGAffineTransform(translationX: x, y: rawY).rotated(by: rotation)
                            ctx.fill(
                                Path(CGRect(x: -halfW, y: -halfH, width: particle.size, height: particle.size * 2)),
                                with: .color(particle.color)
                            )
                        }
                    }
                }
            }
            .ignoresSafeArea()

            // Badge card
            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(milestoneGradient)
                        .frame(width: 110, height: 110)
                        .shadow(color: .orange.opacity(0.5), radius: 20)

                    VStack(spacing: 2) {
                        Text(emoji)
                            .font(.system(size: 36))
                        Text("🔥")
                            .font(.system(size: 22))
                    }
                }

                VStack(spacing: 8) {
                    Text("\(milestone)")
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(milestoneGradient)

                    Text("DAY STREAK")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .tracking(3)
                        .foregroundColor(.white.opacity(0.6))

                    Text(milestoneTitle)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text(milestoneSubtitle)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }

                Button(action: onDismiss) {
                    Text("Keep Going!")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(milestoneGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 32)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color(hex: "12121A") ?? .black)
                    .shadow(color: .black.opacity(0.5), radius: 30)
            )
            .padding(.horizontal, 24)
            .scaleEffect(badgeScale)
            .opacity(badgeOpacity)
        }
        .onAppear {
            startDate = Date()
            withAnimation(.spring(response: 0.5, dampingFraction: 0.65)) {
                badgeScale = 1.0
                badgeOpacity = 1.0
            }
        }
    }
}
