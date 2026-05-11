//
//  GameViewModel.swift
//  Find Me
//
//  Created by Melih Şişkular on 19.04.2026.
//
import Foundation
import SwiftUI
internal import Combine



final class GameViewModel: ObservableObject {
    @Published var players: [PartyPlayer] = []
    
    @Published var currentRound: Int = 1
    @Published var currentSelectorIndex: Int = 0
    @Published var currentGuesserIndex: Int = 0
    
    @Published var footballPlayerNames: [String] = PlayerNameStore.loadPlayerNames()
    
    @Published var currentSecretFootballer = SecretFootballerInput()
    
    @Published var guesses: [Guess] = []
    @Published var remainingLives: [UUID: Int] = [:]
    @Published var roundWinnerID: UUID? = nil
    @Published var roundEnded: Bool = false
    
    @Published var solvedCategories: Set<GuessCategory> = []
    
    @Published var gameFinished: Bool = false
    
    let settingsViewModel: SettingsViewModel
    
    init(settingsViewModel: SettingsViewModel) {
        self.settingsViewModel = settingsViewModel
        print("Oyuncu sayısı:", footballPlayerNames.count)
    }
    
    
    
    func setupPlayers(names: [String]) {
        let cleanedNames = names
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        players = cleanedNames.map { PartyPlayer(name: $0) }
        currentRound = 1
        currentSelectorIndex = 0
        currentGuesserIndex = 0
        currentSecretFootballer = SecretFootballerInput()
        guesses = []
        roundWinnerID = nil
        roundEnded = false
        setupLivesForCurrentTurn()
    }
    
    var totalTurnCount: Int {
        settingsViewModel.gameSettings.playerCount * settingsViewModel.gameSettings.roundCount
    }
    
    var selectorPlayer: PartyPlayer? {
        guard players.indices.contains(currentSelectorIndex) else { return nil }
        return players[currentSelectorIndex]
    }
    
    var guesserPlayers: [PartyPlayer] {
        guard !players.isEmpty else { return [] }
        
        var result: [PartyPlayer] = []
        
        for offset in 1..<players.count {
            let index = (currentSelectorIndex + offset) % players.count
            result.append(players[index])
        }
        
        return result
    }
    
    var currentGuesser: PartyPlayer? {
        guard guesserPlayers.indices.contains(currentGuesserIndex) else { return nil }
        return guesserPlayers[currentGuesserIndex]
    }
    
    var guesserNamesText: String {
        guesserPlayers.map(\.name).joined(separator: ", ")
    }
    
    var isGameFinished: Bool {
        currentRound > settingsViewModel.gameSettings.roundCount
    }
    
    var isLastTurnOfGame: Bool {
        currentRound == settingsViewModel.gameSettings.roundCount &&
        currentSelectorIndex == players.count - 1
    }
    
    var pointMultiplier: Int {
        max(1, 10 - settingsViewModel.gameSettings.guessRightCount)
    }
    
    var categoryCorrectPoint: Int {
        1 * pointMultiplier
    }
    
    var nameCorrectPoint: Int {
        5 * pointMultiplier
    }
    
    private func addPoint(to playerID: UUID, point: Int) {
        guard let index = players.firstIndex(where: { $0.id == playerID }) else { return }
        players[index].score += point
    }
    
    private func removePoint(from playerID: UUID, point: Int) {
        guard let index = players.firstIndex(where: { $0.id == playerID }) else { return }
        players[index].score -= point
    }
    
    func saveSecretFootballer(_ input: SecretFootballerInput) {
        currentSecretFootballer = input
        currentGuesserIndex = 0
        guesses = []
        roundWinnerID = nil
        roundEnded = false
        solvedCategories = []
        setupLivesForCurrentTurn()
    }
    
    func resetGame() {
        players = []
        currentRound = 1
        currentSelectorIndex = 0
        currentGuesserIndex = 0
        currentSecretFootballer = SecretFootballerInput()
        guesses = []
        remainingLives = [:]
        roundWinnerID = nil
        roundEnded = false
        solvedCategories = []
        gameFinished = false
    }
    
    func setupLivesForCurrentTurn() {
        var dict: [UUID: Int] = [:]
        for player in guesserPlayers {
            dict[player.id] = settingsViewModel.gameSettings.guessRightCount
        }
        remainingLives = dict
    }
    
    func remainingLife(for playerID: UUID) -> Int {
        remainingLives[playerID] ?? 0
    }
    
    func playerName(for id: UUID) -> String {
        players.first(where: { $0.id == id })?.name ?? "Bilinmeyen"
    }
    
    func guessesForCurrentTurn() -> [Guess] {
        guesses
    }
    
   
    func submitGuess(category: GuessCategory, value: String) {
        guard let currentGuesser else { return }
        guard !roundEnded else { return }
        guard !solvedCategories.contains(category) else { return }
        
        let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedValue.isEmpty else { return }
        
        let isCorrect = checkGuess(category: category, value: trimmedValue)
        
        triggerHaptic(category: category, isCorrect: isCorrect)
        
        let newGuess = Guess(
            byPlayerID: currentGuesser.id,
            category: category,
            value: trimmedValue,
            isCorrect: isCorrect
        )
        
        guesses.append(newGuess)
        
        if isCorrect {
            if category == .name {
                addPoint(to: currentGuesser.id, point: nameCorrectPoint)
                roundWinnerID = currentGuesser.id
                roundEnded = true
            } else {
                addPoint(to: currentGuesser.id, point: categoryCorrectPoint)
                solvedCategories.insert(category)
            }
        }else {
            if category == .name && settingsViewModel.gameSettings.wrongNameEliminates {
                eliminatePlayer(currentGuesser.id)
            } else {
                reduceLife(for: currentGuesser.id)
            }
            if !roundEnded {
                moveToNextGuesser()
            }
        }
        
    }
        
    
        private func eliminatePlayer(_ playerID: UUID) {
            remainingLives[playerID] = 0
            
            if settingsViewModel.gameSettings.minusPointForElimination {
                removePoint(from: playerID, point: settingsViewModel.gameSettings.penaltyPoint)
            }
            
            if allGuessersOutOfLives {
                roundEnded = true
            }
        }
        
    func checkGuess(category: GuessCategory, value: String) -> Bool {
        switch category {
        case .league:
            return normalize(value) == normalize(currentSecretFootballer.league?.name ?? "")
        case .team:
            return normalize(value) == normalize(currentSecretFootballer.team?.name ?? "")
        case .country:
            return normalize(value) == normalize(currentSecretFootballer.country)
        case .position:
            return normalize(value) == normalize(currentSecretFootballer.position?.rawValue ?? "")
        case .age:
            return normalize(value) == normalize(currentSecretFootballer.ageRange?.rawValue ?? "")
        case .name:
            return normalize(value) == normalize(currentSecretFootballer.name)
        }
    }
    
    private func reduceLife(for playerID: UUID) {
        let oldValue = remainingLives[playerID] ?? 0
        let newValue = max(0, oldValue - 1)
        remainingLives[playerID] = newValue
        
        if newValue == 0 {
            if settingsViewModel.gameSettings.minusPointForElimination {
                removePoint(from: playerID, point: settingsViewModel.gameSettings.penaltyPoint)
            }
        }
        
        if allGuessersOutOfLives {
            roundEnded = true
        }
    }
    
    private func applyPenalty(to playerID: UUID) {
        guard let index = players.firstIndex(where: { $0.id == playerID }) else { return }
        players[index].score -= settingsViewModel.gameSettings.penaltyPoint
    }
    
    var allGuessersOutOfLives: Bool {
        guesserPlayers.allSatisfy { remainingLife(for: $0.id) == 0 }
    }
    
    func moveToNextGuesser() {
        guard !guesserPlayers.isEmpty else { return }
        
        var nextIndex = currentGuesserIndex
        var attempts = 0
        
        repeat {
            nextIndex = (nextIndex + 1) % guesserPlayers.count
            attempts += 1
            
            let nextPlayer = guesserPlayers[nextIndex]
            if remainingLife(for: nextPlayer.id) > 0 {
                currentGuesserIndex = nextIndex
                return
            }
        } while attempts <= guesserPlayers.count
        
        roundEnded = true
    }
    
    func moveToNextTurn() {
        guard !players.isEmpty else { return }
        
        if isLastTurnOfGame {
            gameFinished = true
            return
        }
        
        currentSelectorIndex += 1
        
        if currentSelectorIndex >= players.count {
            currentSelectorIndex = 0
            currentRound += 1
        }
        
        currentGuesserIndex = 0
        currentSecretFootballer = SecretFootballerInput()
        guesses = []
        roundWinnerID = nil
        roundEnded = false
        solvedCategories = []
        setupLivesForCurrentTurn()
    }
    
    
    
    func triggerHaptic(category: GuessCategory, isCorrect: Bool) {
        if category == .name {
            if isCorrect {
                let generator = UIImpactFeedbackGenerator(style: .heavy)
                generator.impactOccurred()
            } else {
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.error)
            }
        } else {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(isCorrect ? .success : .error)
        }
    }
    
    private func normalize(_ text: String) -> String {
        text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: .diacriticInsensitive, locale: .current)
            .lowercased()
    }
}
