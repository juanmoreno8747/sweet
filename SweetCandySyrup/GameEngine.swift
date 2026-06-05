import Foundation

enum CandyKind: String, CaseIterable, Identifiable {
    case apple
    case banana
    case berry
    case blueCandy
    case heartCandy
    case greenJelly

    var id: String { rawValue }

    var assetName: String {
        switch self {
        case .apple: return "TileApple"
        case .banana: return "TileBanana"
        case .berry: return "TileBerry"
        case .blueCandy: return "TileBlueCandy"
        case .heartCandy: return "TileHeart"
        case .greenJelly: return "TileGreenJelly"
        }
    }

    var syrupFlavor: SyrupFlavor {
        switch self {
        case .apple, .banana: return .honey
        case .berry, .heartCandy: return .strawberry
        case .blueCandy: return .blueberry
        case .greenJelly: return .grape
        }
    }
}

enum SyrupFlavor: String, CaseIterable, Identifiable, Hashable {
    case honey
    case strawberry
    case blueberry
    case grape

    var id: String { rawValue }

    var title: String {
        switch self {
        case .honey: return "Honey"
        case .strawberry: return "Strawberry"
        case .blueberry: return "Blueberry"
        case .grape: return "Grape"
        }
    }

    var shortTitle: String {
        switch self {
        case .honey: return "HNY"
        case .strawberry: return "STR"
        case .blueberry: return "BLU"
        case .grape: return "GRP"
        }
    }

    var icon: String {
        switch self {
        case .honey: return "drop.fill"
        case .strawberry: return "heart.fill"
        case .blueberry: return "circle.fill"
        case .grape: return "seal.fill"
        }
    }

    var emoji: String {
        switch self {
        case .honey: return "🍯"
        case .strawberry: return "🍓"
        case .blueberry: return "🫐"
        case .grape: return "🍇"
        }
    }
}

struct SyrupDrop: Identifiable, Equatable {
    let id = UUID()
    let flavor: SyrupFlavor
    let point: BoardPoint
    let amount: Int
}

struct DrinkRecipe: Identifiable, Equatable {
    let id: Int
    let name: String
    let subtitle: String
    let targetMix: [SyrupFlavor: Int]
    let reward: Int

    var emoji: String {
        switch name {
        case "Purple Dream": return "🍇"
        case "Berry Velvet", "Berry Smoothie": return "🧋"
        case "Honey Pop", "Lemon Burst", "Golden Fizz", "Sunbeam Soda": return "🥤"
        case "Unicorn Shake", "Rainbow Cup", "Cloudy Syrup", "Starlight Shake": return "🥤"
        case "Jelly Moon", "Jelly Explosion": return "🍬"
        case "Grape Galaxy", "Velvet Potion": return "🍇"
        case "Berry Comet", "Strawberry Cloud": return "🍓"
        case "Blue Moon Float": return "🫐"
        case "Royal Syrup": return "🍯"
        default: return "🥤"
        }
    }

    static let menu: [DrinkRecipe] = [
        DrinkRecipe(id: 1, name: "Berry Smoothie", subtitle: "Soft berry kitchen classic.", targetMix: [.strawberry: 45, .honey: 25, .blueberry: 30], reward: 38),
        DrinkRecipe(id: 2, name: "Lemon Burst", subtitle: "Bright honey fizz with berry foam.", targetMix: [.honey: 50, .strawberry: 25, .blueberry: 25], reward: 42),
        DrinkRecipe(id: 3, name: "Purple Dream", subtitle: "Velvet grape and blueberry shake.", targetMix: [.grape: 45, .blueberry: 35, .honey: 20], reward: 48),
        DrinkRecipe(id: 4, name: "Jelly Explosion", subtitle: "Festival jelly with a sweet pop.", targetMix: [.grape: 35, .strawberry: 35, .honey: 30], reward: 52),
        DrinkRecipe(id: 5, name: "Unicorn Shake", subtitle: "The cup wants every syrup in tune.", targetMix: [.strawberry: 30, .honey: 25, .blueberry: 25, .grape: 20], reward: 60),
        DrinkRecipe(id: 6, name: "Berry Velvet", subtitle: "A rich berry cup with grape shine.", targetMix: [.strawberry: 50, .blueberry: 30, .grape: 20], reward: 58),
        DrinkRecipe(id: 7, name: "Honey Pop", subtitle: "Golden fizz with a soft fruit finish.", targetMix: [.honey: 60, .strawberry: 20, .blueberry: 20], reward: 54),
        DrinkRecipe(id: 8, name: "Jelly Moon", subtitle: "Deep grape jelly over berry syrup.", targetMix: [.grape: 40, .strawberry: 40, .honey: 20], reward: 56),
        DrinkRecipe(id: 9, name: "Rainbow Cup", subtitle: "Every syrup shares the spotlight.", targetMix: [.honey: 25, .strawberry: 25, .blueberry: 25, .grape: 25], reward: 64),
        DrinkRecipe(id: 10, name: "Golden Fizz", subtitle: "Honey bubbles with a berry spark.", targetMix: [.honey: 55, .strawberry: 25, .grape: 20], reward: 66),
        DrinkRecipe(id: 11, name: "Grape Galaxy", subtitle: "A purple swirl with blue candy stars.", targetMix: [.grape: 50, .blueberry: 30, .honey: 20], reward: 70),
        DrinkRecipe(id: 12, name: "Berry Comet", subtitle: "Fast strawberry syrup and icy blue foam.", targetMix: [.strawberry: 45, .blueberry: 35, .honey: 20], reward: 72),
        DrinkRecipe(id: 13, name: "Sunbeam Soda", subtitle: "Bright honey with a soft grape finish.", targetMix: [.honey: 45, .grape: 30, .strawberry: 25], reward: 74),
        DrinkRecipe(id: 14, name: "Blue Moon Float", subtitle: "Blueberry cream under honey drizzle.", targetMix: [.blueberry: 50, .honey: 30, .grape: 20], reward: 76),
        DrinkRecipe(id: 15, name: "Starlight Shake", subtitle: "The late-night rainbow recipe.", targetMix: [.honey: 20, .strawberry: 30, .blueberry: 30, .grape: 20], reward: 82)
    ]
}

enum CandyPower: Equatable {
    case none
    case rowRocket
    case columnRocket
    case burst
    case syrupBomb
    case rainbow

    var label: String {
        switch self {
        case .none: return ""
        case .rowRocket, .columnRocket: return "JET"
        case .burst: return "3x3"
        case .syrupBomb: return "POP"
        case .rainbow: return "ALL"
        }
    }

    var scoreBonus: Int {
        switch self {
        case .none: return 0
        case .rowRocket, .columnRocket: return 45
        case .burst: return 85
        case .syrupBomb: return 120
        case .rainbow: return 180
        }
    }
}

enum GravityDirection: String {
    case down
    case up
    case left
    case right

    var symbol: String {
        switch self {
        case .down: return "↓"
        case .up: return "↑"
        case .left: return "←"
        case .right: return "→"
        }
    }
}

enum SyrupRoundState: Equatable {
    case active
    case won(stars: Int)
    case lost
}

struct BoardPoint: Hashable {
    let x: Int
    let y: Int

    func distance(to other: BoardPoint) -> Int {
        abs(x - other.x) + abs(y - other.y)
    }
}

struct CandyTile: Identifiable, Equatable {
    let id = UUID()
    var kind: CandyKind
    var syrup: Bool = false
    var power: CandyPower = .none
}

struct PositionedCandyTile: Identifiable {
    let point: BoardPoint
    let tile: CandyTile

    var id: UUID { tile.id }
}

struct CandyRecipe: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let steps: [CandyKind]
    var progress: Int
    let reward: Int

    var currentKind: CandyKind? {
        guard progress < steps.count else { return nil }
        return steps[progress]
    }

    var isComplete: Bool {
        progress >= steps.count
    }
}

struct SyrupRoundResult: Equatable {
    let score: Int
    let coins: Int
    let stars: Int
    let recipesServed: Int
    let movesLeft: Int
    let maxCascade: Int
    let drinkName: String
    let mixAccuracy: Int
    let sugarReward: Int
    let syrupReward: Int
    let candyReward: Int
}

struct GameOutcome {
    var scoreDelta: Int
    var coinDelta: Int
    var message: String
    var removed: Set<BoardPoint>
    var recipesServed: Int = 0
    var powersCreated: Int = 0
    var cascades: Int = 1
    var maxMatchSize: Int = 0
    var syrupDelivered: [SyrupFlavor: Int] = [:]
    var comboName: String?
    var roundResult: SyrupRoundResult?
}

enum GameMoveError: Error {
    case outsideBoard
    case notAdjacent
    case syrupPathTooShort
    case syrupPathTooLong
    case syrupPathBroken
    case roundOver
}

struct SweetHarvestGame {
    let width = 6
    let height = 6
    let targetCup = 100

    private(set) var score = 0
    private(set) var moveCount = 24
    private(set) var cupProgress = 0
    private(set) var stormMeter = 0
    private(set) var syrupCharges = 4
    private(set) var gravity: GravityDirection = .down
    private(set) var activeRecipes: [CandyRecipe] = []
    private(set) var activeDrink = DrinkRecipe.menu[0]
    private(set) var cupMix: [SyrupFlavor: Int] = [:]
    private(set) var syrupDrops: [SyrupDrop] = []
    private(set) var state: SyrupRoundState = .active
    private(set) var recipesServed = 0
    private(set) var maxCascade = 1
    private var cells: [CandyTile?] = []

    init() {
        restart()
    }

    mutating func restart(recipeIndex: Int? = nil) {
        score = 0
        moveCount = 24
        cupProgress = 0
        stormMeter = 0
        syrupCharges = 4
        gravity = .down
        state = .active
        recipesServed = 0
        maxCascade = 1
        cupMix = [:]
        syrupDrops = []
        if let recipeIndex {
            activeDrink = DrinkRecipe.menu[min(max(0, recipeIndex), DrinkRecipe.menu.count - 1)]
        } else {
            activeDrink = DrinkRecipe.menu.randomElement() ?? DrinkRecipe.menu[0]
        }
        cells = Array(repeating: nil, count: width * height)

        fillPlayableBoard()

        activeRecipes = makeIngredientOrders(for: activeDrink)
    }

    func tile(at point: BoardPoint) -> CandyTile? {
        guard contains(point) else { return nil }
        return cells[index(point)]
    }

    func validSwapTargets(from point: BoardPoint) -> Set<BoardPoint> {
        guard contains(point) else { return [] }
        return Set(neighbors(of: point).filter { wouldCreateMatchAfterSwap(point, $0) })
    }

    func suggestedSwap() -> (first: BoardPoint, second: BoardPoint)? {
        for y in 0..<height {
            for x in 0..<width {
                let point = BoardPoint(x: x, y: y)
                let candidates = [
                    BoardPoint(x: x + 1, y: y),
                    BoardPoint(x: x, y: y + 1)
                ].filter(contains)
                for candidate in candidates where wouldCreateMatchAfterSwap(point, candidate) {
                    return (point, candidate)
                }
            }
        }
        return nil
    }

    func wouldCreateMatchAfterSwap(_ first: BoardPoint, _ second: BoardPoint) -> Bool {
        guard contains(first), contains(second), first.distance(to: second) == 1 else { return false }
        let firstPower = tile(at: first)?.power ?? .none
        let secondPower = tile(at: second)?.power ?? .none
        if firstPower != .none || secondPower != .none { return true }

        var copy = self
        copy.cells.swapAt(copy.index(first), copy.index(second))
        return copy.findMatchGroups().isEmpty == false
    }

    var positionedTiles: [PositionedCandyTile] {
        var result: [PositionedCandyTile] = []
        for y in 0..<height {
            for x in 0..<width {
                let point = BoardPoint(x: x, y: y)
                if let tile = tile(at: point) {
                    result.append(PositionedCandyTile(point: point, tile: tile))
                }
            }
        }
        return result
    }

    var cupRatio: Double {
        min(1, Double(cupProgress) / Double(targetCup))
    }

    var mixAccuracy: Int {
        let total = max(1, cupMix.values.reduce(0, +))
        guard total > 0 else { return 0 }

        var error = 0
        for flavor in SyrupFlavor.allCases {
            let actual = Int((Double(cupMix[flavor, default: 0]) / Double(total) * 100).rounded())
            let target = activeDrink.targetMix[flavor, default: 0]
            error += abs(actual - target)
        }
        return max(0, 100 - error / 2)
    }

    var stormReady: Bool {
        stormMeter >= 14
    }

    var syrupReady: Bool {
        syrupCharges > 0
    }

    var canShakeDrink: Bool {
        cupProgress >= 100 || (cupProgress >= 80 && mixAccuracy >= 70)
    }

    var neededSyrupFlavor: SyrupFlavor {
        let total = max(1, cupMix.values.reduce(0, +))
        return activeDrink.targetMix.max { left, right in
            let leftActual = Int((Double(cupMix[left.key, default: 0]) / Double(total) * 100).rounded())
            let rightActual = Int((Double(cupMix[right.key, default: 0]) / Double(total) * 100).rounded())
            return left.value - leftActual < right.value - rightActual
        }?.key ?? .honey
    }

    mutating func swap(_ first: BoardPoint, _ second: BoardPoint) throws -> GameOutcome {
        guard case .active = state else { throw GameMoveError.roundOver }
        guard contains(first), contains(second) else { throw GameMoveError.outsideBoard }
        guard first.distance(to: second) == 1 else { throw GameMoveError.notAdjacent }

        cells.swapAt(index(first), index(second))
        let groups = findMatchGroups()
        let firstPower = tile(at: first)?.power ?? .none
        let secondPower = tile(at: second)?.power ?? .none
        guard groups.isEmpty == false || firstPower != .none || secondPower != .none else {
            cells.swapAt(index(first), index(second))
            return GameOutcome(scoreDelta: 0, coinDelta: 0, message: "TRY A SWEETER LINE", removed: [first, second])
        }

        spendMove()

        let created = powerCreated(from: groups, preferred: second)
        return resolve(groups: groups, powerTriggers: [first, second], createdPower: created, message: created == nil ? "MATCH!" : "POWER CANDY!")
    }

    mutating func pourSyrup(along path: [BoardPoint]) throws -> GameOutcome {
        guard case .active = state else { throw GameMoveError.roundOver }
        guard path.count >= 2 else { throw GameMoveError.syrupPathTooShort }
        guard path.count <= syrupCharges + 1 else { throw GameMoveError.syrupPathTooLong }

        for point in path {
            guard contains(point) else { throw GameMoveError.outsideBoard }
        }
        for (previous, next) in zip(path, path.dropFirst()) {
            guard previous.distance(to: next) == 1 else { throw GameMoveError.syrupPathBroken }
        }

        for point in path {
            cells[index(point)]?.syrup = true
        }

        syrupCharges = max(0, syrupCharges - (path.count - 1))
        gravity = gravityFromPath(path) ?? gravity
        spendMove()

        let syrupSet = Set(path)
        let groups = findMatchGroups()
        if syrupSet.count >= 3 {
            return resolve(groups: groups + [Array(syrupSet)], powerTriggers: [], createdPower: nil, message: "SYRUP CHANNEL!")
        }

        let flavor = activeDrink.targetMix.max(by: { $0.value < $1.value })?.key ?? .honey
        let delivered = deliverSyrupDrops(from: path.map { ($0, flavor) }, baseAmount: 3)
        let bonus = path.count * 18
        score += bonus
        stormMeter = min(14, stormMeter + path.count)
        return finishIfNeeded(GameOutcome(scoreDelta: bonus, coinDelta: max(1, path.count / 2), message: "\(flavor.title.uppercased()) CHANNEL PRIMED", removed: syrupSet, syrupDelivered: delivered))
    }

    mutating func shuffleBoard() -> GameOutcome {
        guard case .active = state else {
            return GameOutcome(scoreDelta: 0, coinDelta: 0, message: "ROUND IS OVER", removed: [])
        }
        let tiles = cells.compactMap { $0 }.shuffled()
        for (cellIndex, tile) in tiles.enumerated() {
            cells[cellIndex] = CandyTile(kind: tile.kind)
        }
        spendMove()
        return finishIfNeeded(GameOutcome(scoreDelta: 0, coinDelta: 0, message: "CANDY SHAKE!", removed: []))
    }

    mutating func shakeDrink() -> GameOutcome {
        guard case .active = state else {
            return GameOutcome(scoreDelta: 0, coinDelta: 0, message: "ROUND IS OVER", removed: [])
        }
        guard canShakeDrink else {
            return GameOutcome(scoreDelta: 0, coinDelta: 0, message: "FILL THE CUP BEFORE SHAKE", removed: [])
        }
        return finishDrinkNow(message: "\(activeDrink.name.uppercased()) COMPLETE!")
    }

    mutating func pourChargedSyrup() -> GameOutcome {
        guard case .active = state else {
            return GameOutcome(scoreDelta: 0, coinDelta: 0, message: "ROUND IS OVER", removed: [])
        }
        guard syrupCharges > 0 else {
            return GameOutcome(scoreDelta: 0, coinDelta: 0, message: "MATCH CANDIES TO CHARGE SYRUP", removed: [])
        }
        let flavor = neededSyrupFlavor
        let path = suggestedSyrupPath(for: flavor, limit: 5)
        for point in path {
            cells[index(point)]?.syrup = true
        }
        syrupCharges = max(0, syrupCharges - 1)
        spendMove()

        let delivered = deliverSyrupDrops(from: path.map { ($0, flavor) }, baseAmount: 6)
        let scoreBonus = path.count * 22
        score += scoreBonus
        stormMeter = min(14, stormMeter + path.count)
        return finishIfNeeded(GameOutcome(
            scoreDelta: scoreBonus,
            coinDelta: max(1, path.count / 2),
            message: "\(flavor.title.uppercased()) POURED!",
            removed: Set(path),
            syrupDelivered: delivered
        ))
    }

    mutating func addSyrupCharges(_ amount: Int) -> GameOutcome {
        guard case .active = state else {
            return GameOutcome(scoreDelta: 0, coinDelta: 0, message: "ROUND IS OVER", removed: [])
        }
        syrupCharges = min(8, syrupCharges + max(0, amount))
        return GameOutcome(scoreDelta: 0, coinDelta: 0, message: "SYRUP SPLASH READY", removed: [])
    }

    mutating func activateSyrupPathBooster() -> GameOutcome {
        guard case .active = state else {
            return GameOutcome(scoreDelta: 0, coinDelta: 0, message: "ROUND IS OVER", removed: [])
        }
        let flavor = neededSyrupFlavor
        let path = suggestedSyrupPath(for: flavor, limit: 5)
        for point in path {
            cells[index(point)]?.syrup = true
        }
        let delivered = deliverSyrupDrops(from: path.map { ($0, flavor) }, baseAmount: 5)
        let scoreBonus = path.count * 18
        score += scoreBonus
        stormMeter = min(14, stormMeter + path.count)
        return finishIfNeeded(GameOutcome(
            scoreDelta: scoreBonus,
            coinDelta: max(1, path.count / 3),
            message: "\(flavor.title.uppercased()) PATH OPENED!",
            removed: Set(path),
            syrupDelivered: delivered
        ))
    }

    mutating func triggerStormBooster() -> GameOutcome {
        guard case .active = state else {
            return GameOutcome(scoreDelta: 0, coinDelta: 0, message: "ROUND IS OVER", removed: [])
        }
        let kind = mostCommonKind() ?? .apple
        let points = Set(positionedTiles.filter { $0.tile.kind == kind }.map(\.point))
        guard !points.isEmpty else {
            return GameOutcome(scoreDelta: 0, coinDelta: 0, message: "STORM NEEDS FRUIT", removed: [])
        }
        stormMeter = 0
        let flavor = kind.syrupFlavor
        let message = activeDrink.targetMix[flavor, default: 0] > 0 ? "\(flavor.title.uppercased()) STORM!" : "SCORE STORM!"
        return resolve(groups: [Array(points)], powerTriggers: [], createdPower: nil, message: message)
    }

    private mutating func resolve(
        groups: [[BoardPoint]],
        powerTriggers: [BoardPoint],
        createdPower: (point: BoardPoint, power: CandyPower)?,
        message: String
    ) -> GameOutcome {
        var totalRemoved: Set<BoardPoint> = []
        var totalPointKinds: [(BoardPoint, CandyKind)] = []
        var totalScore = 0
        var totalCoins = 0
        var served = 0
        var powerCount = createdPower == nil ? 0 : 1
        var cascade = 0
        var maxMatchSize = groups.map(\.count).max() ?? 0
        var pendingGroups = groups
        var pendingPowerTriggers = powerTriggers

        while pendingGroups.isEmpty == false || pendingPowerTriggers.isEmpty == false {
            cascade += 1
            let removal = removalSet(groups: pendingGroups, powerTriggers: pendingPowerTriggers, createdPowerPoint: cascade == 1 ? createdPower?.point : nil)
            if removal.isEmpty { break }
            maxMatchSize = max(maxMatchSize, pendingGroups.map(\.count).max() ?? removal.count)

            let removedPointKinds = removal.compactMap { point -> (BoardPoint, CandyKind)? in
                guard let kind = tile(at: point)?.kind else { return nil }
                return (point, kind)
            }
            let powerBonus = removal.reduce(0) { partial, point in
                partial + (tile(at: point)?.power.scoreBonus ?? 0)
            }

            for point in removal {
                cells[index(point)] = nil
            }

            if cascade == 1, let createdPower {
                cells[index(createdPower.point)] = CandyTile(kind: tileKindForPowerCreation(groups: groups, fallback: .heartCandy), power: createdPower.power)
            }

            collapseAndRefill()
            totalRemoved.formUnion(removal)
            totalPointKinds.append(contentsOf: removedPointKinds)

            let cascadeBonus = max(0, cascade - 1) * 20
            totalScore += removal.count * 34 + cascadeBonus + powerBonus
            totalCoins += max(1, removal.count / 2)

            pendingGroups = cascade < 5 ? findMatchGroups() : []
            pendingPowerTriggers = []
        }

        maxCascade = max(maxCascade, cascade)
        score += totalScore
        stormMeter = min(14, stormMeter + totalRemoved.count)
        syrupCharges = min(8, syrupCharges + totalPointKinds.count / 3)

        let delivered = deliverSyrupDrops(from: totalPointKinds.map { ($0.0, $0.1.syrupFlavor) }, baseAmount: 5)
        let combo = syrupCombo(from: Set(delivered.keys))
        if let combo {
            totalScore += combo.score
            score += combo.score
            totalCoins += combo.coins
        }

        let recipeReward = feedRecipes(with: totalPointKinds.map(\.1))
        score += recipeReward.score
        totalScore += recipeReward.score
        totalCoins += recipeReward.coins
        served += recipeReward.served
        powerCount += totalRemoved.filter { tile(at: $0)?.power != CandyPower.none }.count

        let text = combo?.name ?? recipeReward.message ?? (cascade > 1 ? "CASCADE x\(cascade)!" : message)
        return finishIfNeeded(GameOutcome(
            scoreDelta: totalScore,
            coinDelta: totalCoins,
            message: text,
            removed: totalRemoved,
            recipesServed: served,
            powersCreated: powerCount,
            cascades: max(1, cascade),
            maxMatchSize: maxMatchSize,
            syrupDelivered: delivered,
            comboName: combo?.name
        ))
    }

    private func removalSet(groups: [[BoardPoint]], powerTriggers: [BoardPoint], createdPowerPoint: BoardPoint?) -> Set<BoardPoint> {
        var removal = Set(groups.flatMap { $0 })
        if let createdPowerPoint {
            removal.remove(createdPowerPoint)
        }

        for point in powerTriggers {
            guard let tile = tile(at: point) else { continue }
            switch tile.power {
            case .none:
                break
            case .rowRocket:
                for x in 0..<width { removal.insert(BoardPoint(x: x, y: point.y)) }
            case .columnRocket:
                for y in 0..<height { removal.insert(BoardPoint(x: point.x, y: y)) }
            case .burst:
                for y in max(0, point.y - 1)...min(height - 1, point.y + 1) {
                    for x in max(0, point.x - 1)...min(width - 1, point.x + 1) {
                        removal.insert(BoardPoint(x: x, y: y))
                    }
                }
            case .syrupBomb:
                for entry in positionedTiles where entry.tile.kind == tile.kind {
                    removal.insert(entry.point)
                }
            case .rainbow:
                let targetFlavor = neededSyrupFlavor
                for entry in positionedTiles where entry.tile.kind.syrupFlavor == targetFlavor {
                    removal.insert(entry.point)
                }
            }
        }
        return removal
    }

    private mutating func deliverSyrupDrops(from drops: [(BoardPoint, SyrupFlavor)], baseAmount: Int) -> [SyrupFlavor: Int] {
        var delivered: [SyrupFlavor: Int] = [:]
        syrupDrops = []

        for (point, flavor) in drops {
            let channelBonus = syrupChannelBonus(from: point)
            let amount = baseAmount + channelBonus
            delivered[flavor, default: 0] += amount
            cupMix[flavor, default: 0] += amount
            syrupDrops.append(SyrupDrop(flavor: flavor, point: flowDestination(from: point), amount: amount))
        }

        let total = cupMix.values.reduce(0, +)
        cupProgress = min(targetCup, total)
        return delivered
    }

    private func syrupChannelBonus(from point: BoardPoint) -> Int {
        var bonus = 0
        for y in point.y..<height {
            if tile(at: BoardPoint(x: point.x, y: y))?.syrup == true {
                bonus += 1
            }
        }
        return min(4, bonus)
    }

    private func flowDestination(from point: BoardPoint) -> BoardPoint {
        for y in stride(from: height - 1, through: point.y, by: -1) {
            let candidate = BoardPoint(x: point.x, y: y)
            if tile(at: candidate)?.syrup == true {
                return candidate
            }
        }
        return BoardPoint(x: point.x, y: height - 1)
    }

    private func syrupCombo(from flavors: Set<SyrupFlavor>) -> (name: String, score: Int, coins: Int)? {
        if flavors.contains(.strawberry), flavors.contains(.honey) {
            return ("CANDY LEMONADE!", 70, 2)
        }
        if flavors.contains(.grape), flavors.contains(.strawberry) {
            return ("BERRY EXPLOSION!", 90, 3)
        }
        if flavors.contains(.honey), flavors.contains(.grape) {
            return ("JELLY RAIN!", 85, 3)
        }
        if flavors.contains(.blueberry), flavors.contains(.strawberry) {
            return ("BERRY SHAKE COMBO!", 80, 2)
        }
        return nil
    }

    private mutating func feedRecipes(with kinds: [CandyKind]) -> (score: Int, coins: Int, served: Int, message: String?) {
        var bonusScore = 0
        var bonusCoins = 0
        var completionMessage: String?
        var served = 0

        for kind in kinds {
            for recipeIndex in activeRecipes.indices {
                guard let current = activeRecipes[recipeIndex].currentKind, current == kind else { continue }
                activeRecipes[recipeIndex].progress += 1
                if activeRecipes[recipeIndex].isComplete {
                    bonusScore += activeRecipes[recipeIndex].reward * 3
                    bonusCoins += activeRecipes[recipeIndex].reward / 3
                    served += 1
                    recipesServed += 1
                    completionMessage = "\(activeRecipes[recipeIndex].name.uppercased()) SERVED!"
                    activeRecipes[recipeIndex] = makeRecipe()
                }
                break
            }
        }

        return (bonusScore, bonusCoins, served, completionMessage)
    }

    private mutating func collapseAndRefill() {
        switch gravity {
        case .down:
            for x in 0..<width {
                var line = (0..<height).compactMap { tile(at: BoardPoint(x: x, y: $0)) }
                while line.count < height { line.insert(CandyTile(kind: randomKind()), at: 0) }
                for y in 0..<height { cells[index(x: x, y: y)] = line[y] }
            }
        case .up:
            for x in 0..<width {
                var line = (0..<height).compactMap { tile(at: BoardPoint(x: x, y: $0)) }
                while line.count < height { line.append(CandyTile(kind: randomKind())) }
                for y in 0..<height { cells[index(x: x, y: y)] = line[y] }
            }
        case .right:
            for y in 0..<height {
                var line = (0..<width).compactMap { tile(at: BoardPoint(x: $0, y: y)) }
                while line.count < width { line.insert(CandyTile(kind: randomKind()), at: 0) }
                for x in 0..<width { cells[index(x: x, y: y)] = line[x] }
            }
        case .left:
            for y in 0..<height {
                var line = (0..<width).compactMap { tile(at: BoardPoint(x: $0, y: y)) }
                while line.count < width { line.append(CandyTile(kind: randomKind())) }
                for x in 0..<width { cells[index(x: x, y: y)] = line[x] }
            }
        }
    }

    private func findMatchGroups() -> [[BoardPoint]] {
        var groups: [[BoardPoint]] = []

        for y in 0..<height {
            var streak: [BoardPoint] = []
            var lastKind: CandyKind?
            for x in 0..<width {
                let point = BoardPoint(x: x, y: y)
                let kind = tile(at: point)?.kind
                if kind == lastKind, kind != nil {
                    streak.append(point)
                } else {
                    if streak.count >= 3 { groups.append(streak) }
                    streak = kind == nil ? [] : [point]
                    lastKind = kind
                }
            }
            if streak.count >= 3 { groups.append(streak) }
        }

        for x in 0..<width {
            var streak: [BoardPoint] = []
            var lastKind: CandyKind?
            for y in 0..<height {
                let point = BoardPoint(x: x, y: y)
                let kind = tile(at: point)?.kind
                if kind == lastKind, kind != nil {
                    streak.append(point)
                } else {
                    if streak.count >= 3 { groups.append(streak) }
                    streak = kind == nil ? [] : [point]
                    lastKind = kind
                }
            }
            if streak.count >= 3 { groups.append(streak) }
        }

        return groups
    }

    private func powerCreated(from groups: [[BoardPoint]], preferred: BoardPoint) -> (point: BoardPoint, power: CandyPower)? {
        if let shapePower = shapedPowerCreated(from: groups, preferred: preferred) {
            return shapePower
        }
        guard let group = groups.max(by: { $0.count < $1.count }), group.count >= 4 else { return nil }
        let point = group.contains(preferred) ? preferred : group[group.count / 2]
        if group.count >= 6 {
            return (point, .rainbow)
        }
        if group.count >= 5 {
            return (point, .syrupBomb)
        }
        let isHorizontal = Set(group.map(\.y)).count == 1
        return (point, isHorizontal ? .rowRocket : .columnRocket)
    }

    private func shapedPowerCreated(from groups: [[BoardPoint]], preferred: BoardPoint) -> (point: BoardPoint, power: CandyPower)? {
        let horizontal = groups.filter { Set($0.map(\.y)).count == 1 && $0.count >= 3 }
        let vertical = groups.filter { Set($0.map(\.x)).count == 1 && $0.count >= 3 }

        for row in horizontal {
            let rowSet = Set(row)
            for column in vertical {
                let columnSet = Set(column)
                let intersections = rowSet.intersection(columnSet)
                guard let pivot = intersections.first else { continue }
                let combined = rowSet.union(columnSet)
                let point = combined.contains(preferred) ? preferred : pivot
                if row.count >= 4 || column.count >= 4 {
                    return (point, .rainbow)
                }
                return (point, .burst)
            }
        }

        return nil
    }

    private func tileKindForPowerCreation(groups: [[BoardPoint]], fallback: CandyKind) -> CandyKind {
        for point in groups.flatMap({ $0 }) {
            if let kind = tile(at: point)?.kind {
                return kind
            }
        }
        return fallback
    }

    private mutating func spendMove() {
        moveCount = max(0, moveCount - 1)
    }

    private mutating func finishIfNeeded(_ outcome: GameOutcome) -> GameOutcome {
        var adjusted = outcome
        guard case .active = state else { return adjusted }

        if cupProgress >= targetCup, mixAccuracy >= 70 {
            let stars: Int
            if moveCount >= 8, mixAccuracy >= 88 {
                stars = 3
            } else if moveCount >= 4 || mixAccuracy >= 78 {
                stars = 2
            } else {
                stars = 1
            }
            let resourceBase = activeDrink.reward / 3 + stars * 5
            state = .won(stars: stars)
            adjusted.message = "\(activeDrink.name.uppercased()) READY!"
            adjusted.roundResult = SyrupRoundResult(
                score: score,
                coins: adjusted.coinDelta + stars * 12,
                stars: stars,
                recipesServed: recipesServed,
                movesLeft: moveCount,
                maxCascade: maxCascade,
                drinkName: activeDrink.name,
                mixAccuracy: mixAccuracy,
                sugarReward: resourceBase + 8 + recipesServed * 2,
                syrupReward: resourceBase + cupProgress / 16,
                candyReward: max(5, resourceBase / 2 + stars * 2)
            )
        } else if moveCount == 0 {
            state = .lost
            adjusted.message = cupProgress >= 80 ? "MIX WAS TOO WILD" : "CUP NEEDS MORE SYRUP"
            adjusted.roundResult = SyrupRoundResult(
                score: score,
                coins: adjusted.coinDelta,
                stars: 0,
                recipesServed: recipesServed,
                movesLeft: 0,
                maxCascade: maxCascade,
                drinkName: activeDrink.name,
                mixAccuracy: mixAccuracy,
                sugarReward: max(3, cupProgress / 24),
                syrupReward: max(3, cupProgress / 22),
                candyReward: max(2, recipesServed + 1)
            )
        } else if canShakeDrink {
            adjusted.message = "READY TO SHAKE!"
        } else if cupProgress >= 80, mixAccuracy < 70 {
            adjusted.message = "CUP FULL, MIX NEEDS BALANCE"
        }

        if case .active = state, suggestedSwap() == nil {
            fillPlayableBoard()
            adjusted.message = "BOARD REFRESHED!"
            adjusted.removed = []
        }

        return adjusted
    }

    private mutating func finishDrinkNow(message: String) -> GameOutcome {
        let stars: Int
        if mixAccuracy >= 90 && moveCount >= 8 {
            stars = 3
        } else if mixAccuracy >= 78 || moveCount >= 4 {
            stars = 2
        } else {
            stars = 1
        }
        let resourceBase = activeDrink.reward / 3 + stars * 5
        score += stars * 40
        state = .won(stars: stars)
        return GameOutcome(
            scoreDelta: stars * 40,
            coinDelta: stars * 12,
            message: message,
            removed: [],
            recipesServed: 0,
            roundResult: SyrupRoundResult(
                score: score,
                coins: stars * 12,
                stars: stars,
                recipesServed: recipesServed,
                movesLeft: moveCount,
                maxCascade: maxCascade,
                drinkName: activeDrink.name,
                mixAccuracy: mixAccuracy,
                sugarReward: resourceBase + max(6, moveCount / 2) + recipesServed * 2,
                syrupReward: resourceBase + cupProgress / 16,
                candyReward: max(5, resourceBase / 2 + stars + (mixAccuracy >= 90 ? 3 : 0))
            )
        )
    }

    private func gravityFromPath(_ path: [BoardPoint]) -> GravityDirection? {
        guard let first = path.first, let last = path.last else { return nil }
        let dx = last.x - first.x
        let dy = last.y - first.y
        if abs(dx) > abs(dy) {
            return dx >= 0 ? .right : .left
        }
        return dy >= 0 ? .down : .up
    }

    private func contains(_ point: BoardPoint) -> Bool {
        point.x >= 0 && point.y >= 0 && point.x < width && point.y < height
    }

    private mutating func fillPlayableBoard() {
        var attempts = 0
        repeat {
            cells = Array(repeating: nil, count: width * height)
            for y in 0..<height {
                for x in 0..<width {
                    cells[index(x: x, y: y)] = CandyTile(kind: randomKind(avoiding: BoardPoint(x: x, y: y)))
                }
            }
            attempts += 1
        } while suggestedSwap() == nil && attempts < 30
    }

    private func neighbors(of point: BoardPoint) -> [BoardPoint] {
        [
            BoardPoint(x: point.x + 1, y: point.y),
            BoardPoint(x: point.x - 1, y: point.y),
            BoardPoint(x: point.x, y: point.y + 1),
            BoardPoint(x: point.x, y: point.y - 1)
        ].filter(contains)
    }

    private func index(_ point: BoardPoint) -> Int {
        index(x: point.x, y: point.y)
    }

    private func index(x: Int, y: Int) -> Int {
        y * width + x
    }

    private func randomKind(avoiding point: BoardPoint? = nil) -> CandyKind {
        var kind = CandyKind.allCases.randomElement() ?? .apple
        if let point {
            var guardCount = 0
            while createsInitialMatch(kind: kind, at: point), guardCount < 12 {
                kind = CandyKind.allCases.randomElement() ?? .apple
                guardCount += 1
            }
        }
        return kind
    }

    private func createsInitialMatch(kind: CandyKind, at point: BoardPoint) -> Bool {
        if point.x >= 2,
           cells[index(x: point.x - 1, y: point.y)]?.kind == kind,
           cells[index(x: point.x - 2, y: point.y)]?.kind == kind {
            return true
        }
        if point.y >= 2,
           cells[index(x: point.x, y: point.y - 1)]?.kind == kind,
           cells[index(x: point.x, y: point.y - 2)]?.kind == kind {
            return true
        }
        return false
    }

    private func mostCommonKind() -> CandyKind? {
        let grouped = Dictionary(grouping: positionedTiles.map(\.tile.kind), by: { $0 })
        return grouped.max(by: { $0.value.count < $1.value.count })?.key
    }

    private func suggestedSyrupPath(for flavor: SyrupFlavor, limit: Int) -> [BoardPoint] {
        let flavorPoints = positionedTiles
            .filter { $0.tile.kind.syrupFlavor == flavor }
            .map(\.point)
            .sorted { first, second in
                if first.y == second.y { return first.x < second.x }
                return first.y > second.y
            }

        if let start = flavorPoints.first {
            var path = [start]
            while path.count < limit {
                let current = path[path.count - 1]
                let candidates = [
                    BoardPoint(x: current.x, y: min(height - 1, current.y + 1)),
                    BoardPoint(x: max(0, current.x - 1), y: current.y),
                    BoardPoint(x: min(width - 1, current.x + 1), y: current.y),
                    BoardPoint(x: current.x, y: max(0, current.y - 1))
                ].filter { contains($0) && path.contains($0) == false }
                guard let next = candidates.first else { break }
                path.append(next)
            }
            return path
        }

        return (0..<min(limit, height)).map { BoardPoint(x: width / 2, y: height - 1 - $0) }
    }

    private func makeRecipe() -> CandyRecipe {
        let templates: [(String, [CandyKind], Int)] = [
            ("Berry Foam", [.berry, .blueCandy, .banana], 24),
            ("Honey Heart", [.heartCandy, .banana, .apple], 30),
            ("Grape Jelly", [.greenJelly, .greenJelly, .berry], 28),
            ("Blue Spark", [.blueCandy, .heartCandy, .apple], 22),
            ("Apple Float", [.apple, .berry, .greenJelly], 26)
        ]
        let choice = templates.randomElement() ?? templates[0]
        return CandyRecipe(name: choice.0, steps: choice.1, progress: 0, reward: choice.2)
    }

    private func makeIngredientOrders(for drink: DrinkRecipe) -> [CandyRecipe] {
        drink.targetMix.sorted { $0.value > $1.value }.prefix(3).map { flavor, percent in
            let kind: CandyKind
            switch flavor {
            case .honey: kind = .banana
            case .strawberry: kind = .berry
            case .blueberry: kind = .blueCandy
            case .grape: kind = .greenJelly
            }
            return CandyRecipe(name: "\(flavor.title) \(percent)%", steps: [kind, kind, kind], progress: 0, reward: 18 + percent / 4)
        }
    }
}
