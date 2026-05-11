//
//  SettingViewModel.swift
//  Find Me
//
//  Created by Melih Şişkular on 19.04.2026.
//
import Foundation
import SwiftUI
internal import Combine

final class SettingsViewModel: ObservableObject {
    @Published var gameSettings = GameSettings()
    
    @Published var tempPlayerCount: Int
    @Published var tempRoundCount: Int
    @Published var tempGuessRightCount: Int
    @Published var tempWrongNameEliminates: Bool
    @Published var tempMinusPointForElimination: Bool
    @Published var tempPenaltyPoint : Int
    
    init() {
        let settings = GameSettings()
        self.gameSettings = settings
        
        self.tempPlayerCount = settings.playerCount
        self.tempRoundCount = settings.roundCount
        self.tempGuessRightCount = settings.guessRightCount
        self.tempWrongNameEliminates = settings.wrongNameEliminates
        self.tempMinusPointForElimination = settings.minusPointForElimination
        self.tempPenaltyPoint = settings.penaltyPoint
    }
    
    var tempPointMultiplier: Int {
        max(1, 10 - tempGuessRightCount)
    }
    
    var tempCategoryCorrectPoint: Int {
        1 * tempPointMultiplier
    }
    
    var tempNameCorrectPoint: Int {
        5 * tempPointMultiplier
    }
    
    func saveSettings() {
        gameSettings.playerCount = tempPlayerCount
        gameSettings.roundCount = tempRoundCount
        gameSettings.guessRightCount = tempGuessRightCount
        gameSettings.wrongNameEliminates = tempWrongNameEliminates
        gameSettings.minusPointForElimination = tempMinusPointForElimination
        gameSettings.penaltyPoint = tempPenaltyPoint
    }
    
    func resetTempValues() {
        tempPlayerCount = gameSettings.playerCount
        tempRoundCount = gameSettings.roundCount
        tempGuessRightCount = gameSettings.guessRightCount
        tempWrongNameEliminates = gameSettings.wrongNameEliminates
        tempMinusPointForElimination = gameSettings.minusPointForElimination
        tempPenaltyPoint = gameSettings.penaltyPoint
    }
}
