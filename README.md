# ⚽ Find Me — Football Player Guessing Game

A turn-based multiplayer football guessing game built with **SwiftUI** and **MVVM**.

In each round, one player secretly selects a footballer and enters information about the player. The remaining players take turns making category-based guesses or directly guessing the footballer's name before their lives run out.

The project uses local football data, autocomplete support, configurable game settings, scoring, animations, haptic feedback, and a clean SwiftUI interface.

---

## Previews
<img width="1390" height="575" alt="Group 8-3" src="https://github.com/user-attachments/assets/391aaa42-2cad-45a8-b12a-807d4a1d3cbb" />




---

## How the Game Works

1. Players configure the game settings.
2. One player becomes the selector for the current round.
3. The selector secretly enters a footballer and the player's:
   - League
   - Team
   - Country
   - Position
   - Age range
   - Optional final hint
4. The other players take turns guessing one category at a time.
5. Correct category guesses remain revealed and locked.
6. When the league is discovered, the team picker only shows teams from that league.
7. Players may also directly guess the footballer's name.
8. Wrong guesses reduce the current player's remaining lives.
9. The optional hint becomes visible when players reach their final life.
10. The round ends when:
    - A player correctly guesses the footballer's name, or
    - All available guessing chances are exhausted.
11. Scores are calculated and displayed on the scoreboard.

---



## Architecture

The project follows the **MVVM** pattern:

- **Models** define game entities and football data.
- **Views** contain the SwiftUI interface.
- **ViewModels** manage gameplay state and application logic.
- **Services** handle local JSON reading and data preparation.
- **Resources** store assets and football datasets.

```text
Find Player Name
│
├── Find Me.xcodeproj
│
└── Find Me
    ├── App
    │   └── Find_MeApp.swift
    │
    ├── Models
    │   ├── Footballer.swift
    │   ├── GameRound.swift
    │   ├── GameSettings.swift
    │   ├── Player.swift
    │   └── Resetter.swift
    │
    ├── Resources
    │   ├── Assets.xcassets
    │   ├── FootballData.swift
    │   ├── final_teams_with_...
    │   └── football_players.json
    │
    ├── Services
    │   └── json_reader.swift
    │
    ├── ViewModels
    │   ├── GameViewModel.swift
    │   └── SettingViewModel.swift
    │
    └── Views
        ├── GameView.swift
        ├── HomeView.swift
        ├── PlayerNameView.swift
        ├── ResultsView.swift
        ├── ScoreboardView.swift
        └── SettingsView.swift
```

---

## 🛠️ Technologies

- Swift
- SwiftUI
- MVVM
- ObservableObject
- NavigationStack
- Codable
- Local JSON
- Python data preparation
- SF Symbols
- Haptic feedback

---

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/MelihSiskular/Find_Player_Name.git
```

### 2. Open the project folder

```bash
cd Find_Player_Name
```

### 3. Open the Xcode project

Open:

```text
Find Me.xcodeproj
```

You can also open it from Terminal:

```bash
open "Find Me.xcodeproj"
```

### 4. Select a simulator

In Xcode:

1. Select the **Find Me** scheme.
2. Choose an available iPhone simulator.
3. Confirm that the JSON resource files are included in the application target.

### 5. Run the application

Press:

```text
⌘ + R
```

or click the **Run** button in Xcode.

---

## License

This project is currently shared for educational and portfolio purposes.

---


