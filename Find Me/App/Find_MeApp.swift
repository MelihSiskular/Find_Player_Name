//
//  Find_MeApp.swift
//  Find Me
//
//  Created by Melih Şişkular on 19.04.2026.
//

import SwiftUI

@main
struct Find_MeApp: App {
    
    @StateObject private var settingsVM: SettingsViewModel
    @StateObject private var gameViewModel: GameViewModel
    @StateObject var resetter = NavigationResetter()
    
    
    
    init() {
        let settings = SettingsViewModel()
        _settingsVM = StateObject(wrappedValue: settings)
        _gameViewModel = StateObject(wrappedValue: GameViewModel(settingsViewModel: settings))
    }
    
    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(settingsVM)
                .environmentObject(gameViewModel)
                .environmentObject(resetter)
                .id(resetter.token)
        }
    }
}
