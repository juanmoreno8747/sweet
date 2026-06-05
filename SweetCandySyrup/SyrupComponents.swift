import AudioToolbox
import SwiftUI
import UIKit

extension Color {
    static func candyHex(_ value: Int) -> Color {
        Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }

    static func syrup(_ flavor: SyrupFlavor) -> Color {
        switch flavor {
        case .honey: return .candyHex(0xFFB629)
        case .strawberry: return .candyHex(0xFF2F7C)
        case .blueberry: return .candyHex(0x22C8FF)
        case .grape: return .candyHex(0xA45CFF)
        }
    }
}

struct SyrupBackground: View {
    var stormActive: Bool

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size)
                context.fill(
                    Path(rect),
                    with: .linearGradient(
                        Gradient(colors: [
                            .candyHex(0x168DFF),
                            .candyHex(0xD83DFF),
                            .candyHex(0x9B21F4),
                            .candyHex(0x3B064E)
                        ]),
                        startPoint: .zero,
                        endPoint: CGPoint(x: size.width, y: size.height)
                    )
                )

                let candyClouds: [(CGFloat, CGFloat, CGFloat, Color)] = [
                    (0.18, 0.13, 0.52, .candyHex(0x45D8FF).opacity(0.22)),
                    (0.78, 0.18, 0.54, .candyHex(0xFF4ED6).opacity(0.28)),
                    (0.52, 0.36, 0.74, .candyHex(0x7C48FF).opacity(0.22)),
                    (0.20, 0.72, 0.66, .candyHex(0xFF2F7C).opacity(stormActive ? 0.46 : 0.24))
                ]
                for cloud in candyClouds {
                    let glow = CGRect(
                        x: size.width * cloud.0 - size.width * cloud.2 / 2,
                        y: size.height * cloud.1 - size.width * cloud.2 / 2,
                        width: size.width * cloud.2,
                        height: size.width * cloud.2
                    )
                    context.fill(
                        Path(ellipseIn: glow),
                        with: .radialGradient(
                            Gradient(colors: [cloud.3, .clear]),
                            center: CGPoint(x: glow.midX, y: glow.midY),
                            startRadius: 8,
                            endRadius: glow.width / 2
                        )
                    )
                }

                context.fill(
                    Path(CGRect(x: 0, y: 0, width: size.width, height: size.height * 0.34)),
                    with: .linearGradient(
                        Gradient(colors: [
                            .candyHex(0x140032).opacity(0.46),
                            .candyHex(0x140032).opacity(0.18),
                            .clear
                        ]),
                        startPoint: .zero,
                        endPoint: CGPoint(x: 0, y: size.height * 0.34)
                    )
                )

                let time = timeline.date.timeIntervalSinceReferenceDate
                for index in 0..<58 {
                    let x = CGFloat((index * 53) % Int(size.width))
                    let drift = CGFloat((time * Double(12 + index % 9)).truncatingRemainder(dividingBy: Double(size.height + 100)))
                    let y = (CGFloat(index * 97) + drift).truncatingRemainder(dividingBy: size.height + 100) - 50
                    let radius: CGFloat = index.isMultiple(of: 4) ? 5 : 2.4
                    let colors: [Color] = [.white.opacity(0.7), .candyHex(0xFFF052).opacity(0.6), .candyHex(0xFF2F7C).opacity(0.52), .candyHex(0x22C8FF).opacity(0.58)]
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: radius, height: radius)), with: .color(colors[index % colors.count]))
                }
            }
            .ignoresSafeArea()
        }
    }
}

struct NeonTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 30, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .shadow(color: .white.opacity(0.85), radius: 4)
            .shadow(color: .candyHex(0xFF243D), radius: 16)
    }
}

struct CoinPill: View {
    let value: Int

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
            Text("\(value)")
                .font(.system(size: 16, weight: .black, design: .rounded))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.white.opacity(0.14), in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.18), lineWidth: 1))
    }
}

struct SyrupButtonStyle: ButtonStyle {
    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(colors: [tint, tint.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(.white.opacity(0.16), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct MascotView: View {
    enum Mood {
        case happy
        case cheer
        case storm
        case sad
    }

    let mood: Mood

    var body: some View {
        ZStack {
            Circle()
                .fill(.white.opacity(0.14))
            VStack(spacing: 10) {
                Text(mood == .storm ? "⚡" : mood == .sad ? "🍬" : "🎪")
                    .font(.system(size: 42))
                Text(label)
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(.black.opacity(0.22), in: Capsule())
            }
        }
    }

    private var label: String {
        switch mood {
        case .happy: return "CUP LV"
        case .cheer: return "READY!"
        case .storm: return "RUSH!"
        case .sad: return "TRY"
        }
    }
}

struct StoreShell<Content: View>: View {
    let title: String
    let coins: Int
    let onBack: () -> Void
    let content: Content

    init(title: String, coins: Int, onBack: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.title = title
        self.coins = coins
        self.onBack = onBack
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Button("BACK") { onBack() }
                    .buttonStyle(SyrupButtonStyle(tint: .candyHex(0x22C8FF)))
                    .frame(width: 112)
                Spacer()
                CoinPill(value: coins)
            }

            Text(title)
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundStyle(.white)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    content
                }
                .padding(.bottom, 24)
            }
        }
        .padding(20)
    }
}

struct ShopItemRow: View {
    let title: String
    let subtitle: String
    let price: Int
    let owned: Int
    let tint: Color
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(tint.opacity(0.24))
                .frame(width: 62, height: 62)
                .overlay(Image(systemName: "sparkles").font(.system(size: 23, weight: .bold)).foregroundStyle(tint))

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.72))
                    .lineLimit(2)
                Text("Owned: \(owned)")
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundStyle(Color.candyHex(0xFFF052))
            }

            Spacer()

            Button(action: action) {
                VStack(spacing: 2) {
                    Text("BUY")
                    Text("\(price) ✨")
                }
                .font(.system(size: 13, weight: .black, design: .rounded))
            }
            .buttonStyle(SyrupButtonStyle(tint: tint))
            .frame(width: 86)
        }
        .padding(14)
        .frame(minHeight: 138)
        .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct BuildMapView: View {
    let level: Int

    private let nodes: [(title: String, effect: String, unlock: String)] = [
        ("Kitchen", "+10% Sugar reward", "Level 1"),
        ("Fridge", "Keeps 1 unused syrup", "Unlock after 2 wins"),
        ("Candy Tree", "+1 Candy after wins", "Factory level 2"),
        ("Syrup Fountain", "+1 Syrup Path charge", "Factory level 3"),
        ("Jelly Mixer", "+2 syrup on good mix", "Factory level 4"),
        ("Bubble Oven", "Bigger shake reward", "Factory level 5"),
        ("Grape Tower", "Purple recipes open", "Factory level 6"),
        ("Honey Pipes", "Extra honey delivery", "Factory level 7"),
        ("Berry Lab", "Combo reward boost", "Factory level 8"),
        ("Rainbow Tank", "Rare candy chance", "Factory level 9"),
        ("Dream Kitchen", "Dessert album boost", "Factory level 10"),
        ("Sweet Palace", "Legendary recipes open", "Factory level 11")
    ]

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.white.opacity(0.08))

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 15) {
                    ForEach(Array(nodes.enumerated()), id: \.offset) { index, node in
                        HStack(spacing: 14) {
                            Circle()
                                .fill(index <= level ? Color.candyHex(0x28E16A) : .white.opacity(0.18))
                                .frame(width: 16, height: 16)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(node.title) \(index <= level ? "- Level \(index + 1)" : "- Locked")")
                                    .font(.system(size: 14, weight: .black, design: .rounded))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.78)
                                Text(index <= level ? node.effect : node.unlock)
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.68))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                            }
                            Spacer()
                            Text(index <= level ? "LIVE" : "LOCKED")
                                .font(.system(size: 12, weight: .black, design: .rounded))
                                .foregroundStyle(index <= level ? Color.candyHex(0xFFF052) : .white.opacity(0.5))
                        }
                    }
                }
                .padding(24)
            }
        }
    }
}

struct HudChip: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text(title.uppercased())
                .font(.system(size: 9, weight: .heavy, design: .rounded))
                .foregroundStyle(.white.opacity(0.74))
        }
        .frame(maxWidth: .infinity, minHeight: 40)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(tint.opacity(0.38))
        )
    }
}

struct CandyTileView: View {
    let tile: CandyTile
    let selected: Bool
    let syrupPath: Bool
    let highlighted: Bool
    var suggested: Bool = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.white.opacity(selected || suggested ? 0.26 : 0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(highlighted ? Color.candyHex(0xFFF052) : .white.opacity(0.08), lineWidth: highlighted ? 2 : 1)
                )
                .overlay {
                    if suggested {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.candyHex(0xFFF052), lineWidth: 4)
                            .shadow(color: Color.candyHex(0xFFF052), radius: 12)
                    }
                }

            Image(tile.kind.assetName)
                .resizable()
                .scaledToFit()
                .padding(suggested ? 5 : 8)

            if suggested {
                VStack {
                    HStack {
                        Text("GO")
                            .font(.system(size: 7, weight: .black, design: .rounded))
                            .foregroundStyle(Color.candyHex(0x3B064E))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 3)
                            .background(Color.candyHex(0xFFF052), in: Capsule())
                        Spacer()
                    }
                    Spacer()
                }
                .padding(5)
            }

            if tile.power != .none {
                VStack {
                    HStack {
                        Spacer()
                        Text(tile.power.label)
                            .font(.system(size: tile.power == .rainbow ? 7 : 8, weight: .black, design: .rounded))
                            .foregroundStyle(Color.candyHex(0x2A0729))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 4)
                            .background(powerTint, in: Capsule())
                    }
                    Spacer()
                }
                .padding(5)

                Image(systemName: powerIcon)
                    .font(.system(size: 16, weight: .black))
                    .foregroundStyle(.white)
                    .shadow(color: powerTint, radius: 8)
            }

            if tile.syrup || syrupPath {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.candyHex(0xFFB629), lineWidth: 3)
            }
        }
    }

    private var powerIcon: String {
        switch tile.power {
        case .none: return ""
        case .rowRocket, .columnRocket: return "paperplane.fill"
        case .burst: return "circle.hexagongrid.fill"
        case .syrupBomb: return "burst.fill"
        case .rainbow: return "sparkles"
        }
    }

    private var powerTint: Color {
        switch tile.power {
        case .none: return .clear
        case .rowRocket, .columnRocket: return .candyHex(0x22C8FF)
        case .burst: return .candyHex(0xFD4BDE)
        case .syrupBomb: return .candyHex(0xFFF052)
        case .rainbow: return .candyHex(0x28E16A)
        }
    }
}

struct RecipeTicketView: View {
    let recipe: CandyRecipe

    var body: some View {
        HStack(spacing: 8) {
            Image(recipe.steps.first?.assetName ?? CandyKind.berry.assetName)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .padding(5)
                .background(.white.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(recipe.name.replacingOccurrences(of: " 30%", with: "").uppercased())
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text("\(recipe.progress)/\(recipe.steps.count)  +\(recipe.reward)")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(Color.candyHex(0xFFF052))
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(width: 138, alignment: .leading)
        .frame(minHeight: 54)
        .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct LegacyRecipeTicketView: View {
    let recipe: CandyRecipe

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(recipe.name.uppercased())
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer()
                Text("+\(recipe.reward)")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(Color.candyHex(0xFFF052))
            }

            HStack(spacing: 4) {
                ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, kind in
                    Image(kind.assetName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .opacity(index < recipe.progress ? 0.35 : 1)
                        .overlay {
                            if index == recipe.progress {
                                RoundedRectangle(cornerRadius: 7)
                                    .stroke(Color.candyHex(0xFFF052), lineWidth: 2)
                            }
                        }
                }
            }
        }
        .padding(9)
        .frame(width: 150, alignment: .leading)
        .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct BoosterButton: View {
    let title: String
    let count: Int
    let systemImage: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: systemImage)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                    Text("x\(count)")
                        .foregroundStyle(Color.candyHex(0xFFF052))
                }
                Spacer()
            }
        }
        .buttonStyle(SyrupButtonStyle(tint: count > 0 ? tint : .gray))
        .opacity(count > 0 ? 1 : 0.7)
    }
}

final class GameFeedback {
    static let shared = GameFeedback()

    func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        AudioServicesPlaySystemSound(1104)
    }

    func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        AudioServicesPlaySystemSound(1053)
    }

    func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}

struct CandyProgressStrip: View {
    let title: String
    let value: String
    let progress: Double
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title.uppercased())
                Spacer()
                Text(value)
            }
            .font(.system(size: 11, weight: .black, design: .rounded))
            .foregroundStyle(.white)

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.black.opacity(0.22))
                    Capsule()
                        .fill(LinearGradient(colors: [tint, Color.candyHex(0xFFF052)], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(10, proxy.size.width * min(1, max(0, progress))))
                }
            }
            .frame(height: 10)
        }
        .padding(7)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct StarRow: View {
    let count: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: index < count ? "star.fill" : "star")
                    .font(.system(size: 28, weight: .black))
                    .foregroundStyle(index < count ? Color.candyHex(0xFFF052) : .white.opacity(0.35))
                    .shadow(color: index < count ? Color.candyHex(0xFFB629) : .clear, radius: 8)
            }
        }
    }
}

struct SyrupResultOverlay: View {
    let result: SyrupRoundResult
    let won: Bool
    let onRetry: () -> Void
    let onHome: () -> Void
    @State private var revealStage = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea()
            CandyConfetti(active: won)

            VStack(spacing: 15) {
                MascotView(mood: won ? .cheer : .sad)
                    .frame(width: 112, height: 112)

                Text(won ? "\(result.drinkName.uppercased()) COMPLETE!" : "TRY AGAIN")
                    .font(.system(size: 35, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: Color.candyHex(0xFF2F7C), radius: 12)
                    .scaleEffect(revealStage >= 0 ? 1 : 0.86)

                StarRow(count: min(result.stars, max(0, revealStage)))

                VStack(spacing: 7) {
                    Text(revealStage >= 4 ? (result.stars == 1 ? "1 STAR REWARD" : "\(result.stars) STARS REWARD") : "MIXING REWARD...")
                        .foregroundStyle(Color.candyHex(0xFFF052))
                    Text("Score \(result.score) • Mix \(result.mixAccuracy)%")
                    if revealStage >= 4 {
                        Text("+\(result.sugarReward) Sugar")
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                    }
                    if revealStage >= 5 {
                        Text("+\(result.syrupReward) Syrup")
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                    }
                    if revealStage >= 6 {
                        Text("+\(result.candyReward) Candy")
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                    }
                    if revealStage >= 7 {
                        Text("+\(result.coins) Jelly Coins")
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                    }
                    Text("Recipes \(result.recipesServed) • Cascade x\(max(1, result.maxCascade)) • Moves \(result.movesLeft)")
                }
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(.white.opacity(0.82))
                .animation(.spring(response: 0.34, dampingFraction: 0.72), value: revealStage)

                Button(won ? "PLAY AGAIN" : "RETRY CUP") { onRetry() }
                    .buttonStyle(SyrupButtonStyle(tint: .candyHex(0x28E16A)))

                Button("HOME") { onHome() }
                    .buttonStyle(SyrupButtonStyle(tint: .candyHex(0x22C8FF)))
            }
            .padding(22)
            .background(
                LinearGradient(colors: [Color.candyHex(0xFF2F7C), Color.candyHex(0x1B0030)], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 24, style: .continuous)
            )
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color.candyHex(0xFFF052), lineWidth: 2))
            .padding(24)
        }
        .onAppear {
            revealStage = won ? 0 : 3
            guard won else { return }
            for stage in 1...7 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(stage) * 0.35) {
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.68)) {
                        revealStage = stage
                    }
                }
            }
        }
    }
}

struct CandyConfetti: View {
    let active: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                guard active else { return }
                let time = timeline.date.timeIntervalSinceReferenceDate
                let colors: [Color] = [.candyHex(0xFFF052), .candyHex(0x28E16A), .candyHex(0x22C8FF), .candyHex(0xFF2F7C), .candyHex(0xFD4BDE)]
                for index in 0..<52 {
                    let x = CGFloat((index * 41) % max(1, Int(size.width)))
                    let y = CGFloat((time * Double(70 + index % 8 * 10)).truncatingRemainder(dividingBy: Double(size.height + 90))) - 45
                    let rect = CGRect(x: x, y: y, width: 7 + CGFloat(index % 3), height: 12 + CGFloat(index % 4))
                    context.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(colors[index % colors.count].opacity(0.92)))
                }
            }
            .ignoresSafeArea()
        }
    }
}

struct AchievementBadge: Identifiable {
    let id: String
    let title: String
    let detail: String
    let icon: String
    let goal: Int
}

struct AchievementRow: View {
    let achievement: AchievementBadge
    let unlocked: Bool
    let progress: Int

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: achievement.icon)
                .font(.system(size: 25, weight: .black))
                .foregroundStyle(unlocked ? Color.candyHex(0xFFF052) : .white.opacity(0.38))
                .frame(width: 58, height: 58)
                .background(.white.opacity(unlocked ? 0.16 : 0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 5) {
                Text(achievement.title)
                    .font(.system(size: 19, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(achievement.detail)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.72))
                Text("\(min(progress, achievement.goal))/\(achievement.goal)")
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundStyle(Color.candyHex(0xFFF052))
            }

            Spacer()

            Image(systemName: unlocked ? "checkmark.seal.fill" : "lock.fill")
                .foregroundStyle(unlocked ? Color.candyHex(0x28E16A) : .white.opacity(0.35))
        }
        .padding(15)
        .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct StatTile: View {
    let title: String
    let value: String
    let icon: String
    let tint: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .black))
                .foregroundStyle(tint)
                .frame(width: 48, height: 48)
                .background(.white.opacity(0.14), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(value)
                    .font(.system(size: 21, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(title.uppercased())
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(.white.opacity(0.65))
            }
            Spacer()
        }
        .padding(14)
        .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct ResourceTile: View {
    let title: String
    let value: String
    let icon: String
    let tint: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .black))
                .foregroundStyle(tint)
                .frame(width: 44, height: 44)
                .background(.white.opacity(0.14), in: Circle())

            Text(value)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)

            Text(title.uppercased())
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundStyle(.white.opacity(0.66))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .frame(maxWidth: .infinity)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, minHeight: 118)
        .padding(.horizontal, 8)
        .padding(.vertical, 12)
        .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct DrinkRecipeCard: View {
    let drink: DrinkRecipe
    let cupMix: [SyrupFlavor: Int]
    let progress: Double
    let accuracy: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 10) {
                Text(drink.emoji)
                    .font(.system(size: 22))
                    .frame(width: 32, height: 32)
                    .background(.white.opacity(0.12), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(drink.name.uppercased())
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.76)
                    Text(drink.subtitle)
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.68))
                        .lineLimit(1)
                }
                Spacer()
                Text("MIX \(accuracy)%")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(Color.candyHex(0xFFF052))
            }

            CandyProgressStrip(title: "Cup Fill", value: "\(Int(progress * 100))%", progress: progress, tint: .candyHex(0x28E16A))
                .padding(.horizontal, -10)
                .padding(.vertical, -7)

            HStack(spacing: 7) {
                ForEach(SyrupFlavor.allCases) { flavor in
                    if drink.targetMix[flavor, default: 0] > 0 {
                        SyrupMixPill(
                            flavor: flavor,
                            target: drink.targetMix[flavor, default: 0],
                            actual: actualPercent(for: flavor)
                        )
                    }
                }
            }
        }
        .padding(8)
        .background(.black.opacity(0.23), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(.white.opacity(0.13), lineWidth: 1))
    }

    private func actualPercent(for flavor: SyrupFlavor) -> Int {
        let total = max(1, cupMix.values.reduce(0, +))
        return Int((Double(cupMix[flavor, default: 0]) / Double(total) * 100).rounded())
    }
}

struct SyrupMixPill: View {
    let flavor: SyrupFlavor
    let target: Int
    let actual: Int

    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 3) {
                Image(systemName: flavor.icon)
                    .font(.system(size: 9, weight: .black))
                Text("\(flavor.shortTitle) \(actual)%")
                    .font(.system(size: 8, weight: .black, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }

            Text("GOAL \(target)%")
                .font(.system(size: 7, weight: .black, design: .rounded))
                .foregroundStyle(.white.opacity(0.74))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, minHeight: 32)
        .background(Color.syrup(flavor).opacity(target == 0 ? 0.18 : 0.42), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .stroke(abs(actual - target) <= 8 && target > 0 ? Color.candyHex(0xFFF052) : .white.opacity(0.08), lineWidth: 1.5)
        )
    }
}

struct SyrupDropView: View {
    let drop: SyrupDrop

    var body: some View {
        VStack(spacing: 1) {
            Image(systemName: drop.flavor.icon)
                .font(.system(size: 18, weight: .black))
            Text("+\(drop.amount)")
                .font(.system(size: 9, weight: .black, design: .rounded))
        }
        .foregroundStyle(.white)
        .padding(6)
        .background(Color.syrup(drop.flavor).opacity(0.78), in: Circle())
        .shadow(color: Color.syrup(drop.flavor).opacity(0.65), radius: 8)
    }
}

struct JuiceReaction: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String?
    let tint: Color
    let secondary: Color
    let scale: CGFloat
    let sparkles: Int
}

struct FloatingSyrupReward: Identifiable {
    let id = UUID()
    let flavor: SyrupFlavor
    let amount: Int
}

struct JuiceReactionView: View {
    let reaction: JuiceReaction

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.black.opacity(0.42))
                .frame(width: 330, height: reaction.subtitle == nil ? 104 : 128)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(
                            LinearGradient(colors: [reaction.tint, .white.opacity(0.7), reaction.secondary], startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 2
                        )
                )
                .shadow(color: reaction.tint.opacity(0.45), radius: 24)

            ForEach(0..<reaction.sparkles, id: \.self) { index in
                Image(systemName: index.isMultiple(of: 2) ? "sparkle" : "circle.fill")
                    .font(.system(size: index.isMultiple(of: 3) ? 18 : 10, weight: .black))
                    .foregroundStyle(index.isMultiple(of: 2) ? reaction.secondary : reaction.tint)
                    .offset(x: CGFloat((index % 7) - 3) * 38, y: CGFloat((index / 7) - 1) * 31)
                    .opacity(0.9)
            }

            VStack(spacing: 4) {
                Text(reaction.title)
                    .font(.system(size: max(34, 54 * reaction.scale), weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.white, reaction.tint, reaction.secondary], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .lineLimit(2)
                    .minimumScaleFactor(0.74)
                    .multilineTextAlignment(.center)
                    .shadow(color: reaction.tint.opacity(0.9), radius: 18)
                    .shadow(color: reaction.secondary.opacity(0.6), radius: 28)
                    .shadow(color: .black.opacity(0.78), radius: 2, x: 0, y: 2)

                if let subtitle = reaction.subtitle {
                    Text(subtitle)
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: reaction.secondary.opacity(0.8), radius: 10)
                        .shadow(color: .black.opacity(0.65), radius: 2, x: 0, y: 1)
                }
            }
            .frame(width: 300)
        }
        .padding(28)
        .transition(.scale(scale: 0.62).combined(with: .opacity))
    }
}

struct SyrupSplashLayer: View {
    let flavors: [SyrupFlavor]

    var body: some View {
        ZStack {
            ForEach(Array(flavors.enumerated()), id: \.offset) { flavorIndex, flavor in
                SyrupStreamView(flavor: flavor, lane: flavorIndex)
            }
        }
        .transition(.scale(scale: 0.8).combined(with: .opacity))
    }
}

struct SyrupStreamView: View {
    let flavor: SyrupFlavor
    let lane: Int

    var body: some View {
        ZStack {
            ForEach(0..<16, id: \.self) { index in
                syrupParticle(index: index)
                    .offset(
                        x: laneX + CGFloat((index * 17) % 38) - 19,
                        y: CGFloat((index * 47 + lane * 31) % 360) - 120
                    )
                    .shadow(color: Color.syrup(flavor).opacity(0.72), radius: flavor == .grape ? 18 : 9)
            }

            Text(flavor.shortTitle)
                .font(.system(size: 12, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.syrup(flavor).opacity(0.82), in: Capsule())
                .offset(x: laneX, y: -164)
                .shadow(color: Color.syrup(flavor), radius: 12)
        }
    }

    private var laneX: CGFloat {
        CGFloat(lane - 1) * 76 + (lane == 0 ? -38 : 0)
    }

    @ViewBuilder
    private func syrupParticle(index: Int) -> some View {
        switch flavor {
        case .honey:
            Capsule()
                .fill(LinearGradient(colors: [.candyHex(0xFFF052), .candyHex(0xFFB629)], startPoint: .top, endPoint: .bottom))
                .frame(width: CGFloat(10 + index % 4 * 3), height: CGFloat(22 + index % 5 * 4))
                .rotationEffect(.degrees(Double(index * 19)))
        case .strawberry:
            ZStack {
                Circle().fill(Color.syrup(flavor).opacity(0.78)).frame(width: CGFloat(18 + index % 3 * 8))
                Circle().fill(Color.syrup(flavor).opacity(0.62)).frame(width: 8).offset(x: -12, y: 6)
                Circle().fill(Color.syrup(flavor).opacity(0.62)).frame(width: 7).offset(x: 10, y: -8)
            }
        case .blueberry:
            Capsule()
                .stroke(Color.syrup(flavor).opacity(0.78), lineWidth: CGFloat(3 + index % 3))
                .frame(width: CGFloat(28 + index % 4 * 8), height: CGFloat(10 + index % 2 * 5))
                .rotationEffect(.degrees(Double(index * 13)))
        case .grape:
            Circle()
                .fill(Color.syrup(flavor).opacity(0.32))
                .frame(width: CGFloat(28 + index % 5 * 10), height: CGFloat(28 + index % 5 * 10))
                .blur(radius: 5)
        }
    }
}

struct FloatingRewardsView: View {
    let rewards: [FloatingSyrupReward]

    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            ForEach(rewards) { reward in
                HStack(spacing: 6) {
                    Text(reward.flavor.emoji)
                    Text("+\(reward.amount) \(reward.flavor.title)")
                }
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.syrup(reward.flavor).opacity(0.72), in: Capsule())
                .shadow(color: Color.syrup(reward.flavor).opacity(0.65), radius: 12)
            }
        }
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}
