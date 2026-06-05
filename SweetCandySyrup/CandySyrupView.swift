import SwiftUI

private struct DrinkLabTutorialStep {
    let title: String
    let detail: String
    let icon: String
    let tint: Color

    static let steps: [DrinkLabTutorialStep] = [
        DrinkLabTutorialStep(
            title: "1. Match candies",
            detail: "Tap one candy, then tap a neighbor. Make 3 or more of the same candy.",
            icon: "hand.tap.fill",
            tint: .candyHex(0x22C8FF)
        ),
        DrinkLabTutorialStep(
            title: "2. Follow the tickets",
            detail: "The small tickets under the cup show which candy feeds the recipe.",
            icon: "list.bullet.rectangle.fill",
            tint: .candyHex(0xFD4BDE)
        ),
        DrinkLabTutorialStep(
            title: "3. Fill the cup",
            detail: "Matches create syrup. Fill Cup to 80% and keep Mix at 70% or higher.",
            icon: "drop.fill",
            tint: .candyHex(0xFFB629)
        ),
        DrinkLabTutorialStep(
            title: "4. Watch colors",
            detail: "HNY, STR, BLU, and GRP show your current syrup percent versus the recipe target.",
            icon: "eyedropper.halffull",
            tint: .candyHex(0x28E16A)
        ),
        DrinkLabTutorialStep(
            title: "5. Shake to serve",
            detail: "When the drink is ready, SHAKE glows. Tap it to finish the recipe and get rewards.",
            icon: "shuffle",
            tint: .candyHex(0xFFF052)
        )
    ]
}

private struct DrinkLabTutorialOverlay: View {
    let step: Int
    let onNext: () -> Void
    let onClose: () -> Void

    private var current: DrinkLabTutorialStep {
        DrinkLabTutorialStep.steps[min(step, DrinkLabTutorialStep.steps.count - 1)]
    }

    private var isLast: Bool {
        step >= DrinkLabTutorialStep.steps.count - 1
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.48)
                .ignoresSafeArea()
                .onTapGesture(perform: onClose)

            VStack(spacing: 16) {
                HStack {
                    Text("HOW TO PLAY")
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(.white.opacity(0.72))
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .black))
                            .foregroundStyle(.white)
                            .frame(width: 34, height: 34)
                            .background(.white.opacity(0.14), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                Image(systemName: current.icon)
                    .font(.system(size: 38, weight: .black))
                    .foregroundStyle(.white)
                    .frame(width: 82, height: 82)
                    .background(
                        RadialGradient(colors: [current.tint, current.tint.opacity(0.48)], center: .center, startRadius: 8, endRadius: 58),
                        in: Circle()
                    )
                    .shadow(color: current.tint.opacity(0.55), radius: 18)

                VStack(spacing: 8) {
                    Text(current.title.uppercased())
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)

                    Text(current.detail)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.82))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }

                HStack(spacing: 7) {
                    ForEach(0..<DrinkLabTutorialStep.steps.count, id: \.self) { index in
                        Capsule()
                            .fill(index == step ? current.tint : .white.opacity(0.24))
                            .frame(width: index == step ? 24 : 8, height: 8)
                    }
                }

                Button(action: onNext) {
                    Text(isLast ? "PLAY" : "NEXT")
                        .font(.system(size: 17, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(
                            LinearGradient(colors: [current.tint, .candyHex(0xFD4BDE)], startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(18)
            .frame(maxWidth: 340)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.24), lineWidth: 1))
            .shadow(color: .black.opacity(0.32), radius: 28, y: 16)
            .padding(.horizontal, 20)
        }
    }
}

struct CandySyrupView: View {
    @AppStorage("candyHasSeenDrinkLabTutorial") private var hasSeenDrinkLabTutorial = false
    @Binding var jellyCoins: Int
    @Binding var syrupBoosters: Int
    @Binding var stormBoosters: Int
    var recipeIndex: Int = 0
    var onExit: () -> Void = {}
    var onRoundFinished: (SyrupRoundResult) -> Void = { _ in }

    @State private var game = SweetHarvestGame()
    @State private var selectedPoint: BoardPoint?
    @State private var syrupMode = false
    @State private var syrupPath: [BoardPoint] = []
    @State private var message = "MIX THE DRINK RECIPE"
    @State private var highlighted: Set<BoardPoint> = []
    @State private var result: SyrupRoundResult?
    @State private var boardPulse = 0
    @State private var scorePop = false
    @State private var showNewRecipeConfirm = false
    @State private var shakePulse = false
    @State private var juiceReaction: JuiceReaction?
    @State private var floatingRewards: [FloatingSyrupReward] = []
    @State private var splashFlavors: [SyrupFlavor] = []
    @State private var comboChainText: String?
    @State private var lastCupPercent = 0
    @State private var showHowToPlay = false
    @State private var tutorialStep = 0
    @State private var suggestedHint: Set<BoardPoint> = []
    @State private var didLoadLevelRecipe = false

    var body: some View {
        ZStack {
            SyrupBackground(stormActive: game.stormReady)

            VStack(spacing: 6) {
                topBar
                compactHUD
                drinkPanel
                recipeRail
                board
                controls
                messageBar
            }
            .padding(.horizontal, 10)
            .padding(.top, 4)
            .padding(.bottom, 8)
            .blur(radius: result == nil ? 0 : 1.5)
            .offset(x: shakePulse ? -7 : 0)
            .animation(.spring(response: 0.12, dampingFraction: 0.35), value: shakePulse)

            if splashFlavors.isEmpty == false {
                SyrupSplashLayer(flavors: splashFlavors)
                    .allowsHitTesting(false)
                    .zIndex(2)
            }

            if let juiceReaction {
                JuiceReactionView(reaction: juiceReaction)
                    .allowsHitTesting(false)
                    .zIndex(3)
            }

            VStack {
                HStack {
                    Spacer()
                    if floatingRewards.isEmpty == false {
                        FloatingRewardsView(rewards: floatingRewards)
                            .padding(.trailing, 14)
                            .padding(.top, 128)
                            .zIndex(4)
                    }
                }
                Spacer()
            }
            .allowsHitTesting(false)

            if let result {
                SyrupResultOverlay(
                    result: result,
                    won: result.stars > 0,
                    onRetry: restart,
                    onHome: onExit
                )
                .transition(.scale.combined(with: .opacity))
            }

            if showHowToPlay {
                DrinkLabTutorialOverlay(
                    step: tutorialStep,
                    onNext: advanceTutorial,
                    onClose: closeTutorial
                )
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                .zIndex(8)
            }
        }
        .onAppear {
            if didLoadLevelRecipe == false {
                game.restart(recipeIndex: recipeIndex)
                didLoadLevelRecipe = true
            }
            lastCupPercent = Int(game.cupRatio * 100)
            updateSuggestedHint()
            guard hasSeenDrinkLabTutorial == false else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                    showHowToPlay = true
                }
            }
        }
        .confirmationDialog("Start a new recipe?", isPresented: $showNewRecipeConfirm, titleVisibility: .visible) {
            Button("NEW RECIPE", role: .destructive) { restart() }
            Button("KEEP MIXING", role: .cancel) {}
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            compactButton(title: "HOME", icon: "house.fill", tint: .candyHex(0x22C8FF), minHeight: 40, action: onExit)
                .frame(width: 78)

            Spacer()
            NeonTitle(text: "SWEET!")
                .scaleEffect(0.88)
            Spacer()
            Button {
                tutorialStep = 0
                withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                    showHowToPlay = true
                }
            } label: {
                Image(systemName: "questionmark")
                    .font(.system(size: 16, weight: .black))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(.white.opacity(0.16), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.18), lineWidth: 1))
            }
            .buttonStyle(.plain)

            CoinPill(value: jellyCoins)
        }
        .frame(height: 44)
    }

    private var compactHUD: some View {
        HStack(spacing: 7) {
            HudChip(title: "Score", value: "\(game.score)", tint: .candyHex(0xFF2F7C))
                .scaleEffect(scorePop ? 1.05 : 1)
            HudChip(title: "Moves", value: "\(game.moveCount)", tint: .candyHex(0xFFB629))
            HudChip(title: "Storm", value: "\(game.stormMeter)/14", tint: .candyHex(0x22C8FF))
            HudChip(title: "Paths", value: "\(game.syrupCharges)", tint: .candyHex(0x28E16A))
            Button {
                message = "SYRUP FLOWS \(game.gravity.symbol)"
                GameFeedback.shared.light()
            } label: {
                VStack(spacing: 2) {
                    Text(game.gravity.symbol)
                        .font(.system(size: 20, weight: .black, design: .rounded))
                    Text("DROP")
                        .font(.system(size: 8, weight: .black, design: .rounded))
                }
                .foregroundStyle(.white)
                .frame(width: 44, height: 40)
                .background(Color.candyHex(0xFD4BDE).opacity(0.38), in: Circle())
            }
            .buttonStyle(.plain)
        }
        .animation(.spring(response: 0.24, dampingFraction: 0.7), value: scorePop)
    }

    private var drinkPanel: some View {
        DrinkRecipeCard(
            drink: game.activeDrink,
            cupMix: game.cupMix,
            progress: game.cupRatio,
            accuracy: game.mixAccuracy
        )
    }

    private var recipeRail: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(game.activeRecipes) { recipe in
                    RecipeTicketView(recipe: recipe)
                }
            }
            .padding(.horizontal, 2)
        }
        .frame(height: 58)
    }

    private var board: some View {
        GeometryReader { proxy in
            let spacing: CGFloat = 7
            let cell = (proxy.size.width - spacing * CGFloat(game.width - 1) - 20) / CGFloat(game.width)
            let origin = CGPoint(x: 10 + cell / 2, y: 10 + cell / 2)

            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(game.stormReady ? Color.candyHex(0xFFF052).opacity(0.9) : .white.opacity(0.18), lineWidth: game.stormReady ? 2 : 1)
                    )
                    .shadow(color: game.stormReady ? Color.candyHex(0x22C8FF).opacity(0.4) : .clear, radius: 18)

                ForEach(game.positionedTiles) { entry in
                    Button {
                        tap(entry.point)
                    } label: {
                        CandyTileView(
                            tile: entry.tile,
                            selected: selectedPoint == entry.point,
                            syrupPath: syrupPath.contains(entry.point),
                            highlighted: highlighted.contains(entry.point),
                            suggested: suggestedHint.contains(entry.point)
                        )
                        .frame(width: cell, height: cell)
                        .scaleEffect((highlighted.contains(entry.point) || suggestedHint.contains(entry.point)) ? 1.08 : 1)
                        .animation(.spring(response: 0.24, dampingFraction: 0.65), value: boardPulse)
                    }
                    .buttonStyle(.plain)
                    .disabled(result != nil)
                    .position(
                        x: origin.x + CGFloat(entry.point.x) * (cell + spacing),
                        y: origin.y + CGFloat(entry.point.y) * (cell + spacing)
                    )
                }

                ForEach(game.syrupDrops) { drop in
                    SyrupDropView(drop: drop)
                        .frame(width: cell * 0.72, height: cell * 0.72)
                        .position(
                            x: origin.x + CGFloat(drop.point.x) * (cell + spacing),
                            y: origin.y + CGFloat(drop.point.y) * (cell + spacing)
                        )
                        .transition(.scale.combined(with: .opacity))
                }

                if let comboChainText {
                    Text(comboChainText)
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(Color.candyHex(0xFFF052))
                        .padding(.horizontal, 22)
                        .padding(.vertical, 12)
                        .background(.black.opacity(0.58), in: Capsule())
                        .overlay(Capsule().stroke(.white.opacity(0.36), lineWidth: 1.5))
                        .shadow(color: Color.candyHex(0xFF2F7C), radius: 18)
                        .shadow(color: .black.opacity(0.7), radius: 3, y: 2)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .layoutPriority(10)
    }

    private var controls: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                compactBooster(
                    title: "Syrup Path",
                    count: syrupBoosters,
                    systemImage: "drop.fill",
                    tint: .candyHex(0xFFB629),
                    action: useSyrupBooster
                )

                compactBooster(
                    title: game.stormReady ? "Fruit Storm" : "Storm Spark",
                    count: stormBoosters + (game.stormReady ? 1 : 0),
                    systemImage: "sparkles",
                    tint: .candyHex(0x22C8FF),
                    action: useStormBooster
                )
            }

            HStack(spacing: 8) {
                compactButton(
                    title: game.syrupReady ? "SYRUP" : "LOCKED",
                    icon: "drop.degreesign.fill",
                    tint: .candyHex(0xFFB629),
                    enabled: game.syrupReady
                ) {
                    apply(game.pourChargedSyrup())
                }

                compactButton(
                    title: "SHAKE",
                    icon: "shuffle",
                    tint: game.canShakeDrink ? .candyHex(0x28E16A) : .candyHex(0x22C8FF),
                    enabled: game.canShakeDrink
                ) {
                    withAnimation {
                        shakePulse = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                        shakePulse = false
                    }
                    apply(game.shakeDrink())
                }

                compactButton(title: "NEW RECIPE", icon: "arrow.clockwise", tint: .candyHex(0x28E16A)) {
                    showNewRecipeConfirm = true
                }
            }
        }
        .disabled(result != nil)
    }

    private var messageBar: some View {
        Text(activeHint)
            .font(.system(size: 15, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var activeHint: String {
        if game.canShakeDrink {
            return "DRINK READY: TAP SHAKE"
        }
        if game.cupRatio >= 0.8 && game.mixAccuracy < 70 {
            return "BALANCE COLORS: MIX NEEDS 70%+"
        }
        if syrupMode {
            return "TAP CONNECTED TILES TO DRAW A SYRUP PATH"
        }
        if selectedPoint != nil {
            return highlighted.isEmpty ? "TRY THE GLOWING PAIR" : "TAP A YELLOW MATCH MOVE"
        }
        if suggestedHint.isEmpty == false {
            return "TAP THE GLOWING PAIR TO SWAP"
        }
        if message != "MIX THE DRINK RECIPE" {
            return message
        }
        return "MATCH 3+ CANDIES: FILL CUP TO 80%, THEN SHAKE"
    }

    private func compactButton(title: String, icon: String, tint: Color, minHeight: CGFloat = 46, enabled: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .black))
                Text(title)
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .background(
                LinearGradient(colors: [enabled ? tint : .gray, (enabled ? tint : .gray).opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 15, style: .continuous)
            )
            .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(.white.opacity(0.14), lineWidth: 1))
            .shadow(color: enabled ? tint.opacity(0.28) : .clear, radius: 8)
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.58)
    }

    private func compactBooster(title: String, count: Int, systemImage: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .black))
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                    Text("x\(count)")
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(Color.candyHex(0xFFF052))
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(
                LinearGradient(colors: [count > 0 ? tint : .gray, (count > 0 ? tint : .gray).opacity(0.68)], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(.white.opacity(0.14), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .opacity(count > 0 ? 1 : 0.7)
    }

    private func tap(_ point: BoardPoint) {
        guard result == nil else { return }

        if syrupMode {
            if syrupPath.contains(point) {
                syrupPath.removeAll { $0 == point }
                highlighted = Set(syrupPath)
            } else if syrupPath.last?.distance(to: point) == 1 || syrupPath.isEmpty {
                syrupPath.append(point)
                highlighted = Set(syrupPath)
                GameFeedback.shared.light()
            } else {
                message = "KEEP THE SYRUP CONNECTED"
                GameFeedback.shared.error()
            }
            return
        }

        if let selectedPoint {
            if selectedPoint == point {
                self.selectedPoint = nil
                highlighted = []
                message = "PICK A CANDY TO MIX"
                GameFeedback.shared.light()
                return
            }

            guard highlighted.contains(point) else {
                message = selectedPoint.distance(to: point) == 1 ? "THIS SWAP MAKES NO MATCH" : "PICK A YELLOW MATCH MOVE"
                GameFeedback.shared.error()
                return
            }

            do {
                let outcome = try game.swap(selectedPoint, point)
                apply(outcome)
            } catch {
                message = "NEIGHBORS ONLY"
                GameFeedback.shared.error()
            }
            self.selectedPoint = nil
            highlighted = []
            suggestedHint = []
        } else {
            let targets = game.validSwapTargets(from: point)
            if targets.isEmpty {
                selectedPoint = nil
                highlighted = []
                updateSuggestedHint()
                message = "TRY THE GLOWING PAIR"
                GameFeedback.shared.light()
            } else {
                selectedPoint = point
                highlighted = targets
                suggestedHint = []
                message = "TAP A YELLOW MATCH MOVE"
                GameFeedback.shared.light()
            }
        }
    }

    private func apply(_ outcome: GameOutcome) {
        let previousCupPercent = lastCupPercent
        message = outcome.message
        highlighted = outcome.removed
        suggestedHint = []
        boardPulse += 1
        lastCupPercent = Int(game.cupRatio * 100)

        if outcome.coinDelta > 0 {
            jellyCoins += outcome.coinDelta
        }

        triggerJuice(for: outcome, previousCupPercent: previousCupPercent)

        if outcome.scoreDelta > 0 {
            withAnimation(.spring(response: 0.22, dampingFraction: 0.5)) {
                scorePop = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                scorePop = false
            }
            GameFeedback.shared.success()
        } else if outcome.coinDelta > 0 {
            GameFeedback.shared.light()
        } else {
            GameFeedback.shared.error()
        }

        if let roundResult = outcome.roundResult {
            jellyCoins += max(0, roundResult.coins - outcome.coinDelta)
            onRoundFinished(roundResult)
            withAnimation(.spring(response: 0.45, dampingFraction: 0.76)) {
                result = roundResult
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                guard selectedPoint == nil, result == nil else { return }
                updateSuggestedHint()
            }
        }
    }

    private func pourSyrup() {
        do {
            let outcome = try game.pourSyrup(along: syrupPath)
            apply(outcome)
        } catch {
            message = "CONNECT THE PATH FIRST"
            GameFeedback.shared.error()
        }
        syrupMode = false
        syrupPath = []
    }

    private func useSyrupBooster() {
        guard syrupBoosters > 0 else {
            GameFeedback.shared.error()
            return
        }
        syrupBoosters -= 1
        apply(game.activateSyrupPathBooster())
    }

    private func useStormBooster() {
        if game.stormReady {
            apply(game.triggerStormBooster())
            return
        }

        guard stormBoosters > 0 else {
            GameFeedback.shared.error()
            return
        }
        stormBoosters -= 1
        apply(game.triggerStormBooster())
    }

    private func restart() {
        game.restart(recipeIndex: recipeIndex)
        syrupMode = false
        syrupPath = []
        selectedPoint = nil
        highlighted = []
        suggestedHint = []
        result = nil
        boardPulse = 0
        lastCupPercent = 0
        message = "MIX THE DRINK RECIPE"
        updateSuggestedHint()
    }

    private func updateSuggestedHint() {
        if let hint = game.suggestedSwap() {
            suggestedHint = [hint.first, hint.second]
        } else {
            suggestedHint = []
            message = "NO MOVES: TAP NEW RECIPE"
        }
    }

    private func advanceTutorial() {
        if tutorialStep >= DrinkLabTutorialStep.steps.count - 1 {
            closeTutorial()
            return
        }
        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
            tutorialStep += 1
        }
    }

    private func closeTutorial() {
        hasSeenDrinkLabTutorial = true
        withAnimation(.easeOut(duration: 0.18)) {
            showHowToPlay = false
        }
    }

    private func triggerJuice(for outcome: GameOutcome, previousCupPercent: Int) {
        if outcome.cascades >= 2 {
            withAnimation(.spring(response: 0.26, dampingFraction: 0.62)) {
                comboChainText = "Combo x\(outcome.cascades)"
            }
            clearComboChain()
        }

        let reaction = reactionFor(outcome: outcome, previousCupPercent: previousCupPercent)
        if let reaction {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.55)) {
                juiceReaction = reaction
            }
            if outcome.cascades >= 4 || outcome.maxMatchSize >= 6 {
                screenShake()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.65) {
                withAnimation(.easeOut(duration: 0.32)) {
                    juiceReaction = nil
                }
            }
        }

        if outcome.syrupDelivered.isEmpty == false {
            withAnimation(.spring(response: 0.24, dampingFraction: 0.68)) {
                splashFlavors = Array(outcome.syrupDelivered.keys)
                floatingRewards = outcome.syrupDelivered
                    .sorted { $0.key.title < $1.key.title }
                    .map { FloatingSyrupReward(flavor: $0.key, amount: $0.value) }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.45) {
                withAnimation(.easeOut(duration: 0.28)) {
                    splashFlavors = []
                    floatingRewards = []
                }
            }
        }
    }

    private func reactionFor(outcome: GameOutcome, previousCupPercent: Int) -> JuiceReaction? {
        let cupMilestone = cupMilestoneReaction(previous: previousCupPercent, current: Int(game.cupRatio * 100))
        if let cupMilestone {
            return cupMilestone
        }

        if outcome.cascades >= 6 {
            let title = outcome.cascades >= 7 ? "Ultimate Recipe!" : "Rainbow Shake!"
            return JuiceReaction(title: title, subtitle: "Combo x\(outcome.cascades)", tint: .candyHex(0xFFF052), secondary: .candyHex(0xFD4BDE), scale: 0.9, sparkles: 30)
        }
        if outcome.cascades == 5 {
            return JuiceReaction(title: "Magic Mix!", subtitle: "Combo x5", tint: .candyHex(0xFFF052), secondary: .candyHex(0x22C8FF), scale: 0.86, sparkles: 26)
        }
        if outcome.cascades == 4 {
            return JuiceReaction(title: "Perfect Blend!", subtitle: "Combo x4", tint: .candyHex(0x28E16A), secondary: .candyHex(0xFD4BDE), scale: 0.78, sparkles: 22)
        }
        if outcome.cascades == 3 {
            return JuiceReaction(title: "Delicious!", subtitle: "Combo x3", tint: .candyHex(0xFFB629), secondary: .candyHex(0xFF2F7C), scale: 0.72, sparkles: 18)
        }
        if outcome.cascades == 2 {
            return JuiceReaction(title: "Juicy!", subtitle: "Combo x2", tint: .candyHex(0x22C8FF), secondary: .candyHex(0xFFB629), scale: 0.68, sparkles: 14)
        }
        if outcome.maxMatchSize >= 6 {
            return JuiceReaction(title: "Rainbow Shake!", subtitle: "6+ recipe burst", tint: .candyHex(0x28E16A), secondary: .candyHex(0xFD4BDE), scale: 0.76, sparkles: 22)
        }
        if outcome.maxMatchSize == 5 {
            return JuiceReaction(title: "Magic Mix!", subtitle: "Syrup Pop", tint: .candyHex(0xFFF052), secondary: .candyHex(0xFFB629), scale: 0.68, sparkles: 14)
        }
        if outcome.maxMatchSize == 4 || outcome.powersCreated > 0 {
            return JuiceReaction(title: "Perfect Blend!", subtitle: nil, tint: .candyHex(0xFF2F7C), secondary: .white, scale: 0.62, sparkles: 8)
        }
        return nil
    }

    private func cupMilestoneReaction(previous: Int, current: Int) -> JuiceReaction? {
        let milestones: [(value: Int, title: String)] = [
            (100, "Drink Ready!"),
            (75, "Almost Mixed!"),
            (50, "Getting Juicy!"),
            (25, "Mix Started!")
        ]
        guard let hit = milestones.first(where: { previous < $0.value && current >= $0.value }) else {
            return nil
        }
        let isReady = hit.value == 100
        return JuiceReaction(
            title: hit.title,
            subtitle: isReady ? "SHAKE is glowing" : "Cup \(hit.value)%",
            tint: isReady ? .candyHex(0x28E16A) : .candyHex(0xFFF052),
            secondary: isReady ? .candyHex(0x22C8FF) : .candyHex(0xFF2F7C),
            scale: isReady ? 0.78 : 0.62,
            sparkles: isReady ? 22 : 10
        )
    }

    private func clearComboChain() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) {
            withAnimation(.easeOut(duration: 0.24)) {
                comboChainText = nil
            }
        }
    }

    private func screenShake() {
        withAnimation {
            shakePulse = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            shakePulse = false
        }
    }
}
