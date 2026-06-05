# Sweet Candy Syrup

Full SwiftUI iOS candy-and-fruit puzzle game prototype about mixing magical drinks, guiding syrup, building a dessert factory, and collecting sweets.

## Gameplay

- Swap neighboring tiles to make 3+ matches.
- Each round asks for a named drink recipe such as Berry Smoothie, Purple Dream, Jelly Explosion, or Unicorn Shake.
- Matched candies produce one of four syrup flavors: Honey, Strawberry, Blueberry, or Grape.
- The Candy Cup tracks both fill percentage and mix accuracy against the target drink proportions.
- The level is complete when the cup is filled enough and the mix is balanced.
- Completing ingredient orders gives score and jelly coins, while syrup delivery fills the actual drink.
- Matching 4 tiles creates a row or column rocket candy.
- Matching 5+ tiles creates a burst candy that clears a 3x3 area when matched.
- Use `Syrup Path` to trace a connected channel across the board.
- Channels guide syrup drops, improve delivery, and change the real gravity direction for refills.
- Matched fruit and syrup charge `Fruit Storm`.
- Fruit Storm clears the most common fruit type and pushes the Candy Cup progress.
- The level loop uses a move counter, Candy Cup progress, win/lose states, and 1-3 star results.
- Syrup pairs can trigger named combo moments such as Candy Lemonade, Berry Explosion, Jelly Rain, and Berry Shake Combo.
- Matches award jelly coins, which feed the meta loop.
- Syrup Splash is a real booster that adds syrup charges during a cup.
- Storm Spark is a real booster that clears the most common fruit type.
- The board is now 6x6 for larger, clearer tiles.
- Selecting a candy highlights valid neighboring swap targets.
- Storm Spark also feeds matching recipe ingredients, so boosters affect the main objective.
- Cascades resolve automatically after refill and count toward scoring/results.

## App Flow

- Onboarding teaches drink mixing, syrup channels, and dessert-factory progression.
- Main menu launches the drink round, shop, build screen, dessert album, achievements, guide, or onboarding replay.
- Shop lets players spend jelly coins on booster inventory.
- Completed drinks award Sugar, Syrup, and Candy resources.
- Build screen upgrades a dessert factory with nodes: Kitchen, Fridge, Candy Tree, Syrup Fountain, Sweet Palace.
- Dessert Album unlocks collectibles such as Donut, Cupcake, Cheesecake, Sundae, Lollipop Castle, and Chocolate Volcano.
- Achievements reward wins, 3-star play, recipes served, coins, build progress, cascades, and booster collection.
- Progress is local through `@AppStorage`.

## Visual Direction

The screen follows a bright candy-carnival style:

- PNG sprite assets generated into `Assets.xcassets`
- glossy fruit and candy tokens rendered with `Image(...)`
- beveled board slots with inner glow and specular highlights
- neon title treatment
- animated radial stage background
- drifting sparkles
- pink bottom stage ribbon
- simple SwiftUI mascot character
- score pop, tile highlight, result overlay, storm glow, and confetti animations
- compact recipe tickets with current ingredient highlighting
- drink recipe card with target syrup proportions and current mix accuracy
- visible syrup drops on the board after matches
- power-candy badges for rockets and burst candies
- tile movement animations driven by stable tile IDs
- syrup trail drawing over the board
- win confetti burst
- haptics and short system sound cues for matches, storms, and errors
- animated mascot moods: happy, cheer, storm, sad

## Asset Pipeline

- `Tools/GenerateGameAssets.swift` generates local tile sprites, particles, and prototype jelly WAV files.
- Tile assets live in `SweetCandySyrup/Assets.xcassets/Tile*.imageset`.
- Sound assets live in `SweetCandySyrup/Sounds`.
- Gameplay now uses these assets instead of drawing every candy as a SwiftUI shape.

## Main Files

- `SweetCandySyrup.xcodeproj`: open this in Xcode.
- `SweetCandySyrup/AppFlow.swift`: onboarding, main menu, shop, building, local progression.
- `SweetCandySyrup/GameEngine.swift`: board model, matching, gravity, syrup, scoring, storm logic.
- `SweetCandySyrup/CandySyrupView.swift`: main game screen and interactions.
- `SweetCandySyrup/SyrupComponents.swift`: visual pieces, tokens, background, mascot, buttons, syrup trail, confetti, feedback.

## Build

```sh
xcodebuild -project SweetCandySyrup.xcodeproj -scheme SweetCandySyrup -destination 'generic/platform=iOS Simulator' build
```
