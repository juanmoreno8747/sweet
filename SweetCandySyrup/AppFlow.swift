import SwiftUI

enum FactoryProgression {
    static let maxLevel = 12
}

enum SyrupScreen {
    case menu
    case game
    case shop
    case build
    case desserts
    case achievements
    case guide
    case onboarding
}

enum CandyAchievementCatalog {
    static let all: [AchievementBadge] = [
        AchievementBadge(id: "first_cup", title: "First Drink", detail: "Complete one magical drink.", icon: "trophy.fill", goal: 1),
        AchievementBadge(id: "three_star", title: "Sugar Crown", detail: "Earn a 3-star result.", icon: "star.fill", goal: 3),
        AchievementBadge(id: "recipe_runner", title: "Recipe Runner", detail: "Serve 12 recipes.", icon: "checklist.checked", goal: 12),
        AchievementBadge(id: "coin_jar", title: "Jelly Jar", detail: "Earn 250 jelly coins.", icon: "sparkles", goal: 250),
        AchievementBadge(id: "builder", title: "Factory Builder", detail: "Upgrade the dessert factory three times.", icon: "hammer.fill", goal: 3),
        AchievementBadge(id: "palace", title: "Candy Palace", detail: "Reach factory level 12.", icon: "crown.fill", goal: FactoryProgression.maxLevel),
        AchievementBadge(id: "cascade", title: "Cascade Chef", detail: "Reach a cascade of x3 or better.", icon: "bolt.fill", goal: 3),
        AchievementBadge(id: "collector", title: "Booster Shelf", detail: "Own at least 5 boosters.", icon: "shippingbox.fill", goal: 5),
        AchievementBadge(id: "desserts", title: "Dessert Album", detail: "Unlock 6 dessert collection entries.", icon: "book.closed.fill", goal: 6),
        AchievementBadge(id: "mix_master", title: "Mix Master", detail: "Finish a drink with 90% mix accuracy.", icon: "drop.degreesign.fill", goal: 90)
    ]
}

struct DessertCollectible: Identifiable {
    let id: String
    let title: String
    let detail: String
    let icon: String
    let requiredWins: Int
    let requiredSugar: Int
    let requiredSyrup: Int
    let requiredCandy: Int
}

enum DessertAlbumCatalog {
    static let all: [DessertCollectible] = [
        DessertCollectible(id: "donut", title: "Donut", detail: "A warm sugar ring.", icon: "circle.dashed", requiredWins: 1, requiredSugar: 12, requiredSyrup: 8, requiredCandy: 4),
        DessertCollectible(id: "cupcake", title: "Cupcake", detail: "Tiny carnival frosting.", icon: "birthday.cake.fill", requiredWins: 2, requiredSugar: 30, requiredSyrup: 18, requiredCandy: 10),
        DessertCollectible(id: "cheesecake", title: "Cheesecake", detail: "Soft cream and berry shine.", icon: "square.stack.3d.up.fill", requiredWins: 4, requiredSugar: 55, requiredSyrup: 35, requiredCandy: 20),
        DessertCollectible(id: "sundae", title: "Sundae", detail: "Layered syrup tower.", icon: "takeoutbag.and.cup.and.straw.fill", requiredWins: 6, requiredSugar: 80, requiredSyrup: 60, requiredCandy: 32),
        DessertCollectible(id: "castle", title: "Lollipop Castle", detail: "A tiny sweet kingdom.", icon: "building.columns.fill", requiredWins: 9, requiredSugar: 130, requiredSyrup: 95, requiredCandy: 55),
        DessertCollectible(id: "volcano", title: "Chocolate Volcano", detail: "Late-game molten dessert.", icon: "flame.fill", requiredWins: 12, requiredSugar: 190, requiredSyrup: 145, requiredCandy: 90),
        DessertCollectible(id: "macaron", title: "Macaron Tower", detail: "Pastel stacks for expert mixers.", icon: "circle.grid.2x2.fill", requiredWins: 15, requiredSugar: 250, requiredSyrup: 195, requiredCandy: 120),
        DessertCollectible(id: "waffle", title: "Waffle Cloud", detail: "Honey foam over warm candy squares.", icon: "square.grid.3x3.fill", requiredWins: 18, requiredSugar: 320, requiredSyrup: 250, requiredCandy: 155),
        DessertCollectible(id: "parfait", title: "Rainbow Parfait", detail: "Every syrup layered in glass.", icon: "waterbottle.fill", requiredWins: 22, requiredSugar: 430, requiredSyrup: 340, requiredCandy: 210),
        DessertCollectible(id: "palacecake", title: "Palace Cake", detail: "The final royal dessert build.", icon: "crown.fill", requiredWins: 28, requiredSugar: 620, requiredSyrup: 500, requiredCandy: 310)
    ]
}

struct SyrupRootView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @AppStorage("jellyCoins") private var jellyCoins = 60
    @AppStorage("candyTheaterLevel") private var theaterLevel = 0
    @AppStorage("syrupBoosterCount") private var syrupBoosters = 1
    @AppStorage("stormBoosterCount") private var stormBoosters = 1
    @AppStorage("candyBestScore") private var bestScore = 0
    @AppStorage("candyTotalWins") private var totalWins = 0
    @AppStorage("candyTotalStars") private var totalStars = 0
    @AppStorage("candyBestStars") private var bestStars = 0
    @AppStorage("candyTotalCoinsEarned") private var totalCoinsEarned = 0
    @AppStorage("candyTotalRecipesServed") private var totalRecipesServed = 0
    @AppStorage("candyBestCascade") private var bestCascade = 1
    @AppStorage("candyBestMixAccuracy") private var bestMixAccuracy = 0
    @AppStorage("candySugar") private var sugar = 0
    @AppStorage("candySyrupResource") private var syrupResource = 0
    @AppStorage("candyCandyResource") private var candyResource = 0
    @AppStorage("candyAchievements") private var achievementStore = ""

    @State private var screen: SyrupScreen = .menu
    @State private var lastUnlocks: [AchievementBadge] = []

    var body: some View {
        ZStack {
            SyrupBackground(stormActive: false)

            switch currentScreen {
            case .onboarding:
                OnboardingView {
                    hasSeenOnboarding = true
                    screen = .menu
                }
            case .menu:
                MainMenuView(
                    jellyCoins: jellyCoins,
                    theaterLevel: theaterLevel,
                    bestScore: bestScore,
                    totalWins: totalWins,
                    totalStars: totalStars,
                    sugar: sugar,
                    syrupResource: syrupResource,
                    candyResource: candyResource,
                    nextRecipe: DrinkRecipe.menu[min(totalWins, DrinkRecipe.menu.count - 1)].name,
                    nextDessert: nextDessertTitle,
                    lastUnlocks: lastUnlocks,
                    onPlay: { screen = .game },
                    onShop: { screen = .shop },
                    onBuild: { screen = .build },
                    onDesserts: { screen = .desserts },
                    onAchievements: { screen = .achievements },
                    onGuide: { screen = .guide },
                    onOnboarding: { screen = .onboarding }
                )
            case .game:
                CandySyrupView(
                    jellyCoins: $jellyCoins,
                    syrupBoosters: $syrupBoosters,
                    stormBoosters: $stormBoosters,
                    recipeIndex: min(totalWins, DrinkRecipe.menu.count - 1),
                    onExit: { screen = .menu },
                    onRoundFinished: finishRound
                )
            case .shop:
                ShopView(
                    jellyCoins: $jellyCoins,
                    syrupBoosters: $syrupBoosters,
                    stormBoosters: $stormBoosters,
                    onBack: { screen = .menu },
                    onPurchase: updateAchievements
                )
            case .build:
                BuildView(
                    sugar: $sugar,
                    syrupResource: $syrupResource,
                    candyResource: $candyResource,
                    theaterLevel: $theaterLevel,
                    onBack: { screen = .menu },
                    onUpgrade: updateAchievements
                )
            case .desserts:
                DessertAlbumView(
                    desserts: DessertAlbumCatalog.all,
                    unlocked: unlockedDesserts,
                    sugar: sugar,
                    syrupResource: syrupResource,
                    candyResource: candyResource,
                    wins: totalWins,
                    onBack: { screen = .menu }
                )
            case .achievements:
                AchievementsScreen(unlocked: unlockedAchievements, progress: achievementProgress, onBack: { screen = .menu })
            case .guide:
                GuideView(onBack: { screen = .menu }, onReplayIntro: { screen = .onboarding })
            }
        }
    }

    private var currentScreen: SyrupScreen {
        hasSeenOnboarding ? screen : .onboarding
    }

    private var unlockedAchievements: Set<String> {
        Set(achievementStore.split(separator: ",").map(String.init))
    }

    private func finishRound(_ result: SyrupRoundResult) {
        bestScore = max(bestScore, result.score)
        totalRecipesServed += result.recipesServed
        bestCascade = max(bestCascade, result.maxCascade)
        bestMixAccuracy = max(bestMixAccuracy, result.mixAccuracy)
        sugar += result.sugarReward
        syrupResource += result.syrupReward
        candyResource += result.candyReward

        if result.stars > 0 {
            totalWins += 1
            totalStars += result.stars
            bestStars = max(bestStars, result.stars)
        }

        totalCoinsEarned += result.coins
        updateAchievements()
    }

    private func updateAchievements() {
        var unlocked = unlockedAchievements
        var fresh: [AchievementBadge] = []

        for achievement in CandyAchievementCatalog.all where unlocked.contains(achievement.id) == false {
            let shouldUnlock: Bool
            switch achievement.id {
            case "first_cup": shouldUnlock = totalWins >= 1
            case "three_star": shouldUnlock = bestStars >= 3
            case "recipe_runner": shouldUnlock = totalRecipesServed >= 12
            case "coin_jar": shouldUnlock = totalCoinsEarned >= 250
            case "builder": shouldUnlock = theaterLevel >= 3
            case "palace": shouldUnlock = theaterLevel >= FactoryProgression.maxLevel
            case "cascade": shouldUnlock = bestCascade >= 3
            case "collector": shouldUnlock = syrupBoosters + stormBoosters >= 5
            case "desserts": shouldUnlock = unlockedDesserts.count >= 6
            case "mix_master": shouldUnlock = bestMixAccuracy >= 90
            default: shouldUnlock = false
            }

            if shouldUnlock {
                unlocked.insert(achievement.id)
                fresh.append(achievement)
                jellyCoins += 18
            }
        }

        achievementStore = unlocked.sorted().joined(separator: ",")
        if fresh.isEmpty == false {
            lastUnlocks = fresh
            GameFeedback.shared.success()
        }
    }

    private var unlockedDesserts: Set<String> {
        Set(DessertAlbumCatalog.all.filter { dessert in
            totalWins >= dessert.requiredWins &&
            sugar >= dessert.requiredSugar &&
            syrupResource >= dessert.requiredSyrup &&
            candyResource >= dessert.requiredCandy
        }.map(\.id))
    }

    private var nextDessertTitle: String {
        DessertAlbumCatalog.all.first { unlockedDesserts.contains($0.id) == false }?.title ?? "Collection Complete"
    }

    private var achievementProgress: [String: Int] {
        [
            "first_cup": totalWins,
            "three_star": bestStars,
            "recipe_runner": totalRecipesServed,
            "coin_jar": totalCoinsEarned,
            "builder": theaterLevel,
            "palace": theaterLevel,
            "cascade": bestCascade,
            "collector": syrupBoosters + stormBoosters,
            "desserts": unlockedDesserts.count,
            "mix_master": bestMixAccuracy
        ]
    }
}

struct OnboardingView: View {
    let onStart: () -> Void
    @State private var page = 0

    private let pages = [
        ("MIX DRINKS", "Every round asks for a magical drink with target syrup proportions."),
        ("TRACE SYRUP", "Draw channels to guide Honey, Strawberry, Blueberry, and Grape syrup."),
        ("BUILD DESSERTS", "Win cups to earn Sugar, Syrup, and Candy for your dessert factory.")
    ]

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            NeonTitle(text: "SWEET!")
            MascotView(mood: page == 1 ? .storm : .happy)
                .frame(width: 170, height: 180)

            VStack(spacing: 12) {
                Text(pages[page].0)
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(pages[page].1)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.86))
                    .multilineTextAlignment(.center)
            }
            .padding(18)
            .background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .padding(.horizontal, 24)

            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Capsule()
                        .fill(index == page ? Color.candyHex(0xFFF052) : .white.opacity(0.35))
                        .frame(width: index == page ? 30 : 10, height: 8)
                }
            }

            Button(page == pages.count - 1 ? "PLAY" : "NEXT") {
                if page == pages.count - 1 {
                    onStart()
                } else {
                    page += 1
                }
            }
            .buttonStyle(SyrupButtonStyle(tint: .candyHex(0x28E16A)))
            .padding(.horizontal, 44)
            Spacer()
        }
        .padding()
    }
}

struct MainMenuView: View {
    let jellyCoins: Int
    let theaterLevel: Int
    let bestScore: Int
    let totalWins: Int
    let totalStars: Int
    let sugar: Int
    let syrupResource: Int
    let candyResource: Int
    let nextRecipe: String
    let nextDessert: String
    let lastUnlocks: [AchievementBadge]
    let onPlay: () -> Void
    let onShop: () -> Void
    let onBuild: () -> Void
    let onDesserts: () -> Void
    let onAchievements: () -> Void
    let onGuide: () -> Void
    let onOnboarding: () -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                HStack {
                    CoinPill(value: jellyCoins)
                    Spacer()
                    Button("GUIDE") { onGuide() }
                        .buttonStyle(SyrupButtonStyle(tint: .candyHex(0x22C8FF)))
                        .frame(width: 104)
                }

                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("MAGIC DRINK LAB")
                                .font(.system(size: 12, weight: .black, design: .rounded))
                                .foregroundStyle(.white.opacity(0.7))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                            Text("Sweet Candy Syrup")
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(2)
                                .minimumScaleFactor(0.68)
                                .fixedSize(horizontal: false, vertical: true)
                            Text("Stage \(theaterLevel) • \(totalStars) stars")
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundStyle(Color.candyHex(0xFFF052))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                            Text("Next: \(nextRecipe)")
                                .font(.system(size: 12, weight: .black, design: .rounded))
                                .foregroundStyle(.white.opacity(0.84))
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)
                            Text("Next dessert: \(nextDessert)")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.7))
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        MascotView(mood: .happy)
                            .frame(width: 104, height: 112)
                    }

                    Button("MIX DRINK") { onPlay() }
                        .buttonStyle(SyrupButtonStyle(tint: .candyHex(0x28E16A)))
                }
                .padding(18)
                .background(
                    LinearGradient(colors: [Color.candyHex(0xFF2F7C), Color.candyHex(0x5B1FD8)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 22, style: .continuous)
                )
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.16), lineWidth: 1))

                HStack(spacing: 10) {
                    StatTile(title: "Best Score", value: "\(bestScore)", icon: "chart.line.uptrend.xyaxis", tint: .candyHex(0xFFB629))
                    StatTile(title: "Wins", value: "\(totalWins)", icon: "trophy.fill", tint: .candyHex(0x28E16A))
                }

                HStack(spacing: 10) {
                    ResourceTile(title: "Sugar", value: "\(sugar)", icon: "cube.fill", tint: .candyHex(0xFFF052))
                    ResourceTile(title: "Syrup", value: "\(syrupResource)", icon: "drop.fill", tint: .candyHex(0x22C8FF))
                    ResourceTile(title: "Candy", value: "\(candyResource)", icon: "seal.fill", tint: .candyHex(0xFD4BDE))
                }

                if let unlock = lastUnlocks.first {
                    Label("Unlocked: \(unlock.title)", systemImage: unlock.icon)
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundStyle(Color.candyHex(0xFFF052))
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                }

                HStack(spacing: 10) {
                    Button("SHOP") { onShop() }
                        .buttonStyle(SyrupButtonStyle(tint: .candyHex(0x22C8FF)))
                    Button("BUILD") { onBuild() }
                        .buttonStyle(SyrupButtonStyle(tint: .candyHex(0xFF2F7C)))
                }

                HStack(spacing: 10) {
                    Button("DESSERTS") { onDesserts() }
                        .buttonStyle(SyrupButtonStyle(tint: .candyHex(0x28E16A)))
                    Button("ACHIEVEMENTS") { onAchievements() }
                        .buttonStyle(SyrupButtonStyle(tint: .candyHex(0xFFB629)))
                }

                Button("INTRO") { onOnboarding() }
                    .buttonStyle(SyrupButtonStyle(tint: .candyHex(0xFD4BDE)))
            }
            .padding(20)
        }
    }
}

struct ShopView: View {
    @Binding var jellyCoins: Int
    @Binding var syrupBoosters: Int
    @Binding var stormBoosters: Int
    let onBack: () -> Void
    let onPurchase: () -> Void

    var body: some View {
        StoreShell(title: "SWEET SHOP", coins: jellyCoins, onBack: onBack) {
            ShopItemRow(
                title: "Syrup Splash",
                subtitle: "Adds three syrup charges during a cup.",
                price: 35,
                owned: syrupBoosters,
                tint: .candyHex(0xFFB629)
            ) {
                buy(price: 35) { syrupBoosters += 1 }
            }

            ShopItemRow(
                title: "Storm Spark",
                subtitle: "Clears the most common fruit type.",
                price: 55,
                owned: stormBoosters,
                tint: .candyHex(0x22C8FF)
            ) {
                buy(price: 55) { stormBoosters += 1 }
            }
        }
    }

    private func buy(price: Int, action: () -> Void) {
        guard jellyCoins >= price else {
            GameFeedback.shared.error()
            return
        }
        jellyCoins -= price
        action()
        onPurchase()
        GameFeedback.shared.success()
    }
}

struct BuildView: View {
    @Binding var sugar: Int
    @Binding var syrupResource: Int
    @Binding var candyResource: Int
    @Binding var theaterLevel: Int
    let onBack: () -> Void
    let onUpgrade: () -> Void

    private var sugarPrice: Int { 16 + theaterLevel * 12 }
    private var syrupPrice: Int { 12 + theaterLevel * 10 }
    private var candyPrice: Int { 5 + theaterLevel * 6 }
    private var canUpgrade: Bool {
        theaterLevel < FactoryProgression.maxLevel && sugar >= sugarPrice && syrupResource >= syrupPrice && candyResource >= candyPrice
    }

    var body: some View {
        StoreShell(title: "BUILD FACTORY", coins: sugar, onBack: onBack) {
            VStack(spacing: 16) {
                BuildMapView(level: theaterLevel)
                    .frame(height: 330)

                HStack(spacing: 8) {
                    ResourceTile(title: "Sugar", value: "\(sugar)", icon: "cube.fill", tint: .candyHex(0xFFF052))
                    ResourceTile(title: "Syrup", value: "\(syrupResource)", icon: "drop.fill", tint: .candyHex(0x22C8FF))
                    ResourceTile(title: "Candy", value: "\(candyResource)", icon: "seal.fill", tint: .candyHex(0xFD4BDE))
                }

                Text(theaterLevel >= FactoryProgression.maxLevel ? "Factory complete. Legendary dessert recipes are open." : "Cost: \(sugarPrice) Sugar / \(syrupPrice) Syrup / \(candyPrice) Candy")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.86))
                    .multilineTextAlignment(.center)

                Button(theaterLevel >= FactoryProgression.maxLevel ? "MAX LEVEL" : canUpgrade ? "UPGRADE" : "NEED RESOURCES") {
                    guard theaterLevel < FactoryProgression.maxLevel else { return }
                    guard canUpgrade else {
                        GameFeedback.shared.error()
                        return
                    }
                    sugar -= sugarPrice
                    syrupResource -= syrupPrice
                    candyResource -= candyPrice
                    theaterLevel = min(FactoryProgression.maxLevel, theaterLevel + 1)
                    onUpgrade()
                    GameFeedback.shared.success()
                }
                .buttonStyle(SyrupButtonStyle(tint: canUpgrade ? .candyHex(0x28E16A) : .gray))
                .disabled(theaterLevel >= FactoryProgression.maxLevel || canUpgrade == false)
            }
        }
    }
}

struct DessertAlbumView: View {
    let desserts: [DessertCollectible]
    let unlocked: Set<String>
    let sugar: Int
    let syrupResource: Int
    let candyResource: Int
    let wins: Int
    let onBack: () -> Void

    var body: some View {
        StoreShell(title: "DESSERT ALBUM", coins: unlocked.count, onBack: onBack) {
            HStack(spacing: 8) {
                ResourceTile(title: "Sugar", value: "\(sugar)", icon: "cube.fill", tint: .candyHex(0xFFF052))
                ResourceTile(title: "Syrup", value: "\(syrupResource)", icon: "drop.fill", tint: .candyHex(0x22C8FF))
                ResourceTile(title: "Candy", value: "\(candyResource)", icon: "seal.fill", tint: .candyHex(0xFD4BDE))
            }

            ForEach(desserts) { dessert in
                DessertRow(dessert: dessert, unlocked: unlocked.contains(dessert.id), wins: wins, sugar: sugar, syrupResource: syrupResource, candyResource: candyResource)
            }
        }
    }
}

struct DessertRow: View {
    let dessert: DessertCollectible
    let unlocked: Bool
    let wins: Int
    let sugar: Int
    let syrupResource: Int
    let candyResource: Int

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: dessert.icon)
                .font(.system(size: 27, weight: .black))
                .foregroundStyle(unlocked ? Color.candyHex(0xFFF052) : .white.opacity(0.38))
                .frame(width: 62, height: 62)
                .background(.white.opacity(unlocked ? 0.16 : 0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 5) {
                Text(dessert.title)
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(unlocked ? dessert.detail : requirementText)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.72))
                Text(unlocked ? rewardText : "Reward: \(rewardText)")
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundStyle(Color.candyHex(0xFFF052))
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: unlocked ? "checkmark.seal.fill" : "lock.fill")
                .foregroundStyle(unlocked ? Color.candyHex(0x28E16A) : .white.opacity(0.35))
        }
        .padding(15)
        .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var requirementText: String {
        "Need \(max(0, dessert.requiredWins - wins)) wins, \(max(0, dessert.requiredSugar - sugar)) sugar, \(max(0, dessert.requiredSyrup - syrupResource)) syrup, \(max(0, dessert.requiredCandy - candyResource)) candy"
    }

    private var rewardText: String {
        switch dessert.id {
        case "donut": return "+5% score bonus"
        case "cupcake": return "Unlock Strawberry recipes"
        case "cheesecake": return "+1 Sugar reward"
        case "sundae": return "+1 Syrup reward"
        case "castle": return "Rare recipe preview"
        default: return "Legendary factory glow"
        }
    }
}

struct AchievementsScreen: View {
    let unlocked: Set<String>
    let progress: [String: Int]
    let onBack: () -> Void

    var body: some View {
        StoreShell(title: "ACHIEVEMENTS", coins: unlocked.count, onBack: onBack) {
            ForEach(CandyAchievementCatalog.all) { achievement in
                AchievementRow(achievement: achievement, unlocked: unlocked.contains(achievement.id), progress: progress[achievement.id, default: 0])
            }
        }
    }
}

struct GuideView: View {
    let onBack: () -> Void
    let onReplayIntro: () -> Void

    var body: some View {
        StoreShell(title: "GUIDE", coins: 0, onBack: onBack) {
            GuideCard(title: "Win", detail: "Fill the cup to 80% and keep the syrup mix close to the drink recipe.", icon: "trophy.fill", tint: .candyHex(0x28E16A))
            GuideCard(title: "Power Candy", detail: "Match 4 to create a rocket. Match 5 or more to create a 3x3 burst.", icon: "bolt.fill", tint: .candyHex(0xFFF052))
            GuideCard(title: "Syrup", detail: "Candy matches create syrup drops. Channels guide drops and improve delivery.", icon: "drop.fill", tint: .candyHex(0xFFB629))
            GuideCard(title: "Combos", detail: "Mixed syrup pairs create Candy Lemonade, Berry Explosion, and Jelly Rain.", icon: "sparkles", tint: .candyHex(0x22C8FF))
            GuideCard(title: "Factory", detail: "Completed drinks reward Sugar, Syrup, and Candy for builds and desserts.", icon: "hammer.fill", tint: .candyHex(0xFD4BDE))
            Button("REPLAY INTRO") { onReplayIntro() }
                .buttonStyle(SyrupButtonStyle(tint: .candyHex(0xFD4BDE)))
        }
    }
}

struct GuideCard: View {
    let title: String
    let detail: String
    let icon: String
    let tint: Color

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 25, weight: .black))
                .foregroundStyle(tint)
                .frame(width: 58, height: 58)
                .background(.white.opacity(0.14), in: Circle())
            VStack(alignment: .leading, spacing: 6) {
                Text(title.uppercased())
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.74))
            }
            Spacer()
        }
        .padding(15)
        .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
