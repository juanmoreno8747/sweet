import SwiftUI
import UIKit
import UserNotifications
import FirebaseAnalytics
import FirebaseCore
import FirebaseMessaging

@main
struct SweetCandySyrupApp: App {
    @UIApplicationDelegateAdaptor(SweetCandySyrupAppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if let productShot = ProductShotMode.current {
                ProductShotView(mode: productShot)
            } else if let showcase = JuiceShowcaseMode.current {
                JuiceShowcaseView(mode: showcase)
            } else {
                SweetCandySyrupLaunchView()
            }
            #else
            SweetCandySyrupLaunchView()
            #endif
        }
    }
}

struct SweetCandySyrupLaunchView: View {
    var body: some View {
        SweetCandySyrupWebRootFlow(
            configuration: .standardPreset,
            requestReviewBeforeCheck: false
        ) {
            SyrupRootView()
        }
    }
}

final class SweetCandySyrupAppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()
        Analytics.setAnalyticsCollectionEnabled(true)
        Analytics.logEvent(AnalyticsEventAppOpen, parameters: nil)

        UNUserNotificationCenter.current().delegate = self
        Messaging.messaging().delegate = self
        requestPushAuthorization(application)

        return true
    }

    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        Messaging.messaging().apnsToken = deviceToken
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        print("Push registration failed: \(error.localizedDescription)")
    }

    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let fcmToken else { return }
        print("Firebase Messaging token: \(fcmToken)")
        Analytics.setUserProperty("enabled", forName: "push_token_available")
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .badge, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        Analytics.logEvent("push_open", parameters: [
            "notification_id": response.notification.request.identifier
        ])
        completionHandler()
    }

    private func requestPushAuthorization(_ application: UIApplication) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error {
                print("Push authorization failed: \(error.localizedDescription)")
                return
            }

            guard granted else { return }

            DispatchQueue.main.async {
                application.registerForRemoteNotifications()
            }
        }
    }
}

#if DEBUG
enum ProductShotMode: String, CaseIterable {
    case menu
    case boardStart
    case boardMove
    case combo
    case sensational
    case syrup
    case specials
    case ready
    case result
    case build
    case desserts
    case achievements

    static var current: ProductShotMode? {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-productShot"),
              args.indices.contains(index + 1) else {
            return nil
        }
        return ProductShotMode(rawValue: args[index + 1])
    }
}

struct ProductShotView: View {
    let mode: ProductShotMode
    @State private var coins = 160
    @State private var sugar = 148
    @State private var syrup = 126
    @State private var candy = 62
    @State private var factoryLevel = 5

    var body: some View {
        ZStack {
            SyrupBackground(stormActive: mode == .combo || mode == .sensational || mode == .ready || mode == .result)

            switch mode {
            case .menu:
                MainMenuView(
                    jellyCoins: coins,
                    theaterLevel: 7,
                    bestScore: 4280,
                    totalWins: 12,
                    totalStars: 31,
                    sugar: sugar,
                    syrupResource: syrup,
                    candyResource: candy,
                    nextRecipe: DrinkRecipe.menu[7].name,
                    nextDessert: "Rainbow Parfait",
                    lastUnlocks: [],
                    onPlay: {},
                    onShop: {},
                    onBuild: {},
                    onDesserts: {},
                    onAchievements: {},
                    onGuide: {},
                    onOnboarding: {}
                )
            case .build:
                BuildView(sugar: $sugar, syrupResource: $syrup, candyResource: $candy, theaterLevel: $factoryLevel, onBack: {}, onUpgrade: {})
            case .desserts:
                DessertAlbumView(
                    desserts: DessertAlbumCatalog.all,
                    unlocked: ["donut", "cupcake", "cheesecake", "sundae"],
                    sugar: sugar,
                    syrupResource: syrup,
                    candyResource: candy,
                    wins: 12,
                    onBack: {}
                )
            case .achievements:
                AchievementsScreen(
                    unlocked: ["first_cup", "three_star", "recipe_runner", "cascade"],
                    progress: ["first_cup": 1, "three_star": 3, "recipe_runner": 12, "coin_jar": 160, "builder": 5, "palace": 5, "cascade": 4, "collector": 3, "desserts": 4, "mix_master": 92],
                    onBack: {}
                )
            case .result:
                ProductBoardShot(mode: mode)
                SyrupResultOverlay(
                    result: SyrupRoundResult(
                        score: 4280,
                        coins: 42,
                        stars: 3,
                        recipesServed: 4,
                        movesLeft: 9,
                        maxCascade: 5,
                        drinkName: "Rainbow Cup",
                        mixAccuracy: 94,
                        sugarReward: 44,
                        syrupReward: 48,
                        candyReward: 20
                    ),
                    won: true,
                    onRetry: {},
                    onHome: {}
                )
            default:
                ProductBoardShot(mode: mode)
            }
        }
    }
}

struct ProductBoardShot: View {
    let mode: ProductShotMode

    var body: some View {
        ZStack {
            VStack(spacing: 5) {
                HStack(spacing: 10) {
                    Button {} label: {
                        HStack(spacing: 7) {
                            Image(systemName: "house.fill")
                            Text("HOME")
                        }
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 96, height: 50)
                        .background(Color.candyHex(0x22C8FF), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    NeonTitle(text: "SWEET!")
                        .scaleEffect(0.88)
                    Spacer()
                    CoinPill(value: 160)
                }

                HStack(spacing: 7) {
                    HudChip(title: "Score", value: mode == .boardStart ? "0" : "2040", tint: .candyHex(0xFF2F7C))
                    HudChip(title: "Moves", value: mode == .boardStart ? "24" : "18", tint: .candyHex(0xFFB629))
                    HudChip(title: "Storm", value: mode == .combo || mode == .sensational ? "14/14" : "8/14", tint: .candyHex(0x22C8FF))
                    HudChip(title: "Paths", value: "6", tint: .candyHex(0x28E16A))
                    HudChip(title: "Drop", value: "↓", tint: .candyHex(0xFD4BDE))
                }

                DrinkRecipeCard(
                    drink: drink,
                    cupMix: cupMix,
                    progress: progress,
                    accuracy: accuracy
                )

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        ForEach(sampleRecipes) { recipe in
                            RecipeTicketView(recipe: recipe)
                        }
                    }
                    .padding(.horizontal, 2)
                }
                .frame(height: 58)

                sampleBoard
                    .frame(maxWidth: 350)
                    .padding(.top, 2)

                HStack(spacing: 8) {
                    ProductActionTile(title: "Syrup Path", count: "x1", icon: "drop.fill", tint: .candyHex(0xFFB629))
                    ProductActionTile(title: "Storm Spark", count: mode == .combo || mode == .sensational ? "x1" : "x0", icon: "sparkles", tint: .candyHex(0x22C8FF))
                }
                HStack(spacing: 8) {
                    ProductActionTile(title: "SYRUP", count: "", icon: "drop.degreesign.fill", tint: .candyHex(0xFFB629), compact: true)
                    ProductActionTile(title: "SHAKE", count: "", icon: "shuffle", tint: mode == .ready ? .candyHex(0x28E16A) : .gray, compact: true)
                    ProductActionTile(title: "NEW RECIPE", count: "", icon: "arrow.clockwise", tint: .candyHex(0x28E16A), compact: true)
                }

                Text(bottomText)
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(.horizontal, 10)
            .padding(.top, 40)
            .padding(.bottom, 8)

            if mode == .combo {
                JuiceReactionView(reaction: JuiceReaction(title: "Magic Mix!", subtitle: "Combo x5", tint: .candyHex(0xFFF052), secondary: .candyHex(0x22C8FF), scale: 0.86, sparkles: 26))
            }
            if mode == .sensational {
                JuiceReactionView(reaction: JuiceReaction(title: "Sensational!", subtitle: "Combo x5", tint: .candyHex(0xFFF052), secondary: .candyHex(0xFD4BDE), scale: 0.9, sparkles: 30))
            }
            if mode == .syrup {
                SyrupSplashLayer(flavors: SyrupFlavor.allCases)
                VStack {
                    Spacer()
                    FloatingRewardsView(rewards: [
                        FloatingSyrupReward(flavor: .honey, amount: 12),
                        FloatingSyrupReward(flavor: .strawberry, amount: 10),
                        FloatingSyrupReward(flavor: .blueberry, amount: 8),
                        FloatingSyrupReward(flavor: .grape, amount: 9)
                    ])
                    .padding(.bottom, 132)
                }
            }
            if mode == .ready {
                JuiceReactionView(reaction: JuiceReaction(title: "Drink Ready!", subtitle: "Tap SHAKE", tint: .candyHex(0x28E16A), secondary: .candyHex(0x22C8FF), scale: 0.78, sparkles: 22))
            }
        }
    }

    private var drink: DrinkRecipe {
        mode == .boardStart ? DrinkRecipe.menu[1] : DrinkRecipe.menu[8]
    }

    private var progress: Double {
        switch mode {
        case .boardStart: return 0
        case .ready, .result: return 1
        default: return 0.72
        }
    }

    private var accuracy: Int {
        mode == .boardStart ? 50 : (mode == .ready || mode == .result ? 94 : 82)
    }

    private var cupMix: [SyrupFlavor: Int] {
        mode == .boardStart ? [:] : [.honey: 28, .strawberry: 24, .blueberry: 24, .grape: 20]
    }

    private var sampleRecipes: [CandyRecipe] {
        [
            CandyRecipe(name: "Honey 25%", steps: [.banana, .banana, .banana], progress: mode == .boardStart ? 0 : 2, reward: 24),
            CandyRecipe(name: "Strawberry 30%", steps: [.berry, .berry, .berry], progress: mode == .boardStart ? 0 : 1, reward: 25),
            CandyRecipe(name: "Blueberry 25%", steps: [.blueCandy, .blueCandy, .blueCandy], progress: mode == .boardStart ? 0 : 2, reward: 24)
        ]
    }

    private var sampleBoard: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 7), count: 6), spacing: 7) {
            ForEach(0..<36, id: \.self) { index in
                CandyTileView(
                    tile: tile(for: index),
                    selected: mode == .boardMove && index == 15,
                    syrupPath: mode == .syrup && index.isMultiple(of: 7),
                    highlighted: highlightedIndices.contains(index),
                    suggested: (mode == .boardStart || mode == .boardMove) && suggestedIndices.contains(index)
                )
                .aspectRatio(1, contentMode: .fit)
            }
        }
        .padding(10)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.18), lineWidth: 1))
    }

    private var highlightedIndices: Set<Int> {
        switch mode {
        case .combo, .sensational: return [7, 8, 9, 13, 14, 15, 20, 21]
        case .syrup: return [6, 12, 18, 24, 30]
        case .ready: return [13, 14, 15]
        default: return []
        }
    }

    private var suggestedIndices: Set<Int> { [15, 21] }

    private var bottomText: String {
        switch mode {
        case .boardStart: return "TAP THE GLOWING PAIR TO SWAP"
        case .boardMove: return "TAP THE MOVE PAIR TO MIX"
        case .combo: return "COMBO CHAIN: KEEP MIXING"
        case .sensational: return "SENSATIONAL COMBO CHAIN"
        case .syrup: return "SYRUP FLOWS INTO THE RECIPE"
        case .specials: return "SPECIAL CANDIES CLEAR BIG AREAS"
        case .ready: return "DRINK READY: TAP SHAKE"
        default: return "MATCH 3+ CANDIES TO FILL THE CUP"
        }
    }

    private func tile(for index: Int) -> CandyTile {
        let kinds: [CandyKind] = [
            .banana, .greenJelly, .apple, .blueCandy, .greenJelly, .heartCandy,
            .apple, .heartCandy, .greenJelly, .banana, .berry, .apple,
            .blueCandy, .heartCandy, .blueCandy, .greenJelly, .blueCandy, .greenJelly,
            .apple, .greenJelly, .banana, .blueCandy, .greenJelly, .heartCandy,
            .banana, .apple, .banana, .heartCandy, .berry, .blueCandy,
            .berry, .greenJelly, .blueCandy, .apple, .banana, .greenJelly
        ]
        var tile = CandyTile(kind: kinds[index % kinds.count], syrup: mode == .syrup && index.isMultiple(of: 7))
        if mode == .specials {
            switch index {
            case 8: tile.power = .rowRocket
            case 14: tile.power = .syrupBomb
            case 20: tile.power = .burst
            case 26: tile.power = .rainbow
            default: break
            }
        }
        return tile
    }
}

struct ProductActionTile: View {
    let title: String
    let count: String
    let icon: String
    let tint: Color
    var compact = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: compact ? 15 : 19, weight: .black))
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: compact ? 14 : 16, weight: .black, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if count.isEmpty == false {
                    Text(count)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundStyle(Color.candyHex(0xFFF052))
                }
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, minHeight: compact ? 44 : 52)
        .background(LinearGradient(colors: [tint, tint.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(.white.opacity(0.14), lineWidth: 1))
        .opacity(tint == .gray ? 0.65 : 1)
    }
}

enum JuiceShowcaseMode: String {
    case sweet
    case nice
    case superHit
    case juicy
    case delicious
    case amazing
    case sensational
    case legendary
    case syrup
    case cup
    case specials
    case complete

    static var current: JuiceShowcaseMode? {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-juiceShowcase"),
              args.indices.contains(index + 1) else {
            return nil
        }
        return JuiceShowcaseMode(rawValue: args[index + 1])
    }

    var title: String {
        switch self {
        case .sweet: return "4 Match Reaction"
        case .nice: return "5 Match Reaction"
        case .superHit: return "6+ Match Reaction"
        case .juicy: return "Combo x2"
        case .delicious: return "Combo x3"
        case .amazing: return "Combo x4"
        case .sensational: return "Combo x5"
        case .legendary: return "Combo x6+"
        case .syrup: return "Syrup Splashes"
        case .cup: return ""
        case .specials: return "Special Candies"
        case .complete: return "Recipe Complete"
        }
    }
}

struct JuiceShowcaseView: View {
    let mode: JuiceShowcaseMode

    var body: some View {
        ZStack {
            SyrupBackground(stormActive: mode == .legendary || mode == .complete)

            VStack(spacing: 10) {
                HStack {
                    Text("JUICE QA")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundStyle(.white.opacity(0.72))
                    Spacer()
                    CoinPill(value: 45)
                }

                if mode.title.isEmpty == false {
                    Text(mode.title.uppercased())
                        .font(.system(size: 25, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: Color.candyHex(0xFF2F7C), radius: 14)
                }

                DrinkRecipeCard(
                    drink: DrinkRecipe.menu[4],
                    cupMix: [.honey: 25, .strawberry: 30, .blueberry: 25, .grape: 20],
                    progress: mode == .cup ? 1 : 0.82,
                    accuracy: 92
                )

                showcaseBoard
                    .frame(maxWidth: 360)

                HStack(spacing: 8) {
                    Text("Combo x\(comboNumber)")
                    Text("•")
                    Text("Cup \(mode == .cup ? 100 : 82)%")
                }
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(Color.candyHex(0xFFF052))
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity)
                .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 18)

            switch mode {
            case .syrup:
                SyrupSplashLayer(flavors: SyrupFlavor.allCases)
                VStack {
                    Spacer()
                    FloatingRewardsView(rewards: [
                        FloatingSyrupReward(flavor: .honey, amount: 12),
                        FloatingSyrupReward(flavor: .strawberry, amount: 10),
                        FloatingSyrupReward(flavor: .blueberry, amount: 8),
                        FloatingSyrupReward(flavor: .grape, amount: 9)
                    ])
                    .padding(.bottom, 110)
                }
            case .complete:
                SyrupResultOverlay(
                    result: SyrupRoundResult(
                        score: 4280,
                        coins: 36,
                        stars: 3,
                        recipesServed: 4,
                        movesLeft: 9,
                        maxCascade: 6,
                        drinkName: "Unicorn Shake",
                        mixAccuracy: 94,
                        sugarReward: 12,
                        syrupReward: 8,
                        candyReward: 5
                    ),
                    won: true,
                    onRetry: {},
                    onHome: {}
                )
            case .cup:
                JuiceReactionView(reaction: JuiceReaction(
                    title: "Drink Ready!",
                    subtitle: "Shake the cup",
                    tint: .candyHex(0x28E16A),
                    secondary: .candyHex(0x22C8FF),
                    scale: 0.78,
                    sparkles: 22
                ))
            default:
                JuiceReactionView(reaction: reaction)
            }
        }
    }

    private var showcaseBoard: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 7), count: 6), spacing: 7) {
            ForEach(0..<36, id: \.self) { index in
                CandyTileView(
                    tile: tile(for: index),
                    selected: index == 14,
                    syrupPath: index.isMultiple(of: 7),
                    highlighted: highlightedIndices.contains(index)
                )
                .aspectRatio(1, contentMode: .fit)
            }
        }
        .padding(10)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.18), lineWidth: 1))
    }

    private var highlightedIndices: Set<Int> {
        switch mode {
        case .sweet: return [13, 14, 15, 16]
        case .nice: return [8, 13, 14, 15, 20]
        case .superHit, .legendary: return [7, 8, 13, 14, 15, 20, 21]
        case .juicy: return [13, 14, 15, 20, 21, 22]
        case .delicious: return [6, 12, 18, 19, 20, 21]
        case .amazing, .sensational: return [7, 8, 9, 13, 14, 15, 20, 21]
        default: return [13, 14, 15]
        }
    }

    private var comboNumber: Int {
        switch mode {
        case .juicy: return 2
        case .delicious: return 3
        case .amazing: return 4
        case .sensational: return 5
        case .legendary: return 6
        default: return 1
        }
    }

    private var reaction: JuiceReaction {
        switch mode {
        case .sweet:
            return JuiceReaction(title: "Perfect Blend!", subtitle: nil, tint: .candyHex(0xFF2F7C), secondary: .white, scale: 0.62, sparkles: 8)
        case .nice:
            return JuiceReaction(title: "Magic Mix!", subtitle: "Syrup Pop", tint: .candyHex(0xFFF052), secondary: .candyHex(0xFFB629), scale: 0.68, sparkles: 14)
        case .superHit:
            return JuiceReaction(title: "Rainbow Shake!", subtitle: "6+ recipe burst", tint: .candyHex(0x28E16A), secondary: .candyHex(0xFD4BDE), scale: 0.76, sparkles: 22)
        case .juicy:
            return JuiceReaction(title: "Juicy!", subtitle: "Combo x2", tint: .candyHex(0x22C8FF), secondary: .candyHex(0xFFB629), scale: 0.68, sparkles: 14)
        case .delicious:
            return JuiceReaction(title: "Delicious!", subtitle: "Combo x3", tint: .candyHex(0xFFB629), secondary: .candyHex(0xFF2F7C), scale: 0.72, sparkles: 18)
        case .amazing:
            return JuiceReaction(title: "Perfect Blend!", subtitle: "Combo x4", tint: .candyHex(0x28E16A), secondary: .candyHex(0xFD4BDE), scale: 0.78, sparkles: 22)
        case .sensational:
            return JuiceReaction(title: "Magic Mix!", subtitle: "Combo x5", tint: .candyHex(0xFFF052), secondary: .candyHex(0x22C8FF), scale: 0.86, sparkles: 26)
        case .legendary:
            return JuiceReaction(title: "Rainbow Shake!", subtitle: "Combo x6", tint: .candyHex(0xFFF052), secondary: .candyHex(0xFD4BDE), scale: 0.9, sparkles: 30)
        default:
            return JuiceReaction(title: "Perfect Blend!", subtitle: nil, tint: .candyHex(0xFF2F7C), secondary: .white, scale: 0.62, sparkles: 8)
        }
    }

    private func tile(for index: Int) -> CandyTile {
        let kinds = CandyKind.allCases
        var tile = CandyTile(kind: kinds[index % kinds.count], syrup: index.isMultiple(of: 7))
        if mode == .specials {
            switch index {
            case 8: tile.power = .rowRocket
            case 14: tile.power = .syrupBomb
            case 20: tile.power = .burst
            case 26: tile.power = .rainbow
            default: break
            }
        } else if highlightedIndices.contains(index), mode == .nice {
            tile.power = .syrupBomb
        } else if highlightedIndices.contains(index), mode == .superHit || mode == .legendary {
            tile.power = .rainbow
        }
        return tile
    }
}
#endif
