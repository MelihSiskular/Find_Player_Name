//
//  GameView.swift
//  Find Me
//
//  Created by Melih Şişkular on 19.04.2026.
//

import SwiftUI

struct TurnOwnerIntroView: View {
    @EnvironmentObject var gameViewModel: GameViewModel
    @EnvironmentObject var settingsVM: SettingsViewModel
    
    @State private var goToSecretSetup = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.07, green: 0.09, blue: 0.16),
                    Color(red: 0.10, green: 0.18, blue: 0.28),
                    Color(red: 0.04, green: 0.32, blue: 0.22)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 22) {
                Spacer()
                
                VStack(spacing: 14) {
                    Text("Round \(gameViewModel.currentRound)")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.75))
                    
                    Text("Bu Tur Oyuncu Seçecek")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                    
                    Text(gameViewModel.selectorPlayer?.name ?? "-")
                        .font(.system(size: 34, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                }
                
                VStack(alignment: .leading, spacing: 14) {
                    Text("Tahmin Yapacak Oyuncular")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    VStack(spacing: 10) {
                        ForEach(gameViewModel.guesserPlayers) { player in
                            HStack {
                                Image(systemName: "person.fill")
                                Text(player.name)
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                            .foregroundStyle(.white)
                            .padding()
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                }
                .padding(18)
                .background(Color.white.opacity(0.10))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.white.opacity(0.14), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(.horizontal, 22)
                
                Button {
                    goToSecretSetup = true
                } label: {
                    HStack {
                        Image(systemName: "arrow.right.circle.fill")
                        Text("Telefonu Devret")
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .padding(.horizontal, 22)
                
                Spacer()
            }
        }
        .navigationDestination(isPresented: $goToSecretSetup) {
            PrivateReadyView()
                .environmentObject(gameViewModel)
                .environmentObject(settingsVM)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}


struct PrivateReadyView: View {
    @EnvironmentObject var gameViewModel: GameViewModel
    @EnvironmentObject var settingsVM: SettingsViewModel
    
    @State private var goToSecretEntry = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.07, green: 0.09, blue: 0.16),
                    Color(red: 0.10, green: 0.18, blue: 0.28),
                    Color(red: 0.04, green: 0.32, blue: 0.22)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "eye.slash.fill")
                    .font(.system(size: 58, weight: .bold))
                    .foregroundStyle(.white)
                
                Text("Telefonu Gizle")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                
                Text("Bu ekranı sadece \(gameViewModel.selectorPlayer?.name ?? "oyuncu") görsün.")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                
                Text("Hazırsan gizli futbolcuyu oluşturma ekranına geç.")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                
                Button {
                    goToSecretEntry = true
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Hazırım")
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .padding(.horizontal, 22)
                .padding(.top, 10)
                
                Spacer()
            }
        }
        .navigationDestination(isPresented: $goToSecretEntry) {
            SecretPlayerEntryView()
                .environmentObject(gameViewModel)
                .environmentObject(settingsVM)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}



struct SecretPlayerEntryView: View {
    @EnvironmentObject var gameViewModel: GameViewModel
    @EnvironmentObject var settingsVM: SettingsViewModel
    
    @State private var input = SecretFootballerInput()
    @State private var goToGuessScreen = false
    @State private var showAlert = false
    
    private var filteredSecretPlayerNames: [String] {
        let query = input.name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard query.count >= 3 else { return [] }
        
        return Array(
            gameViewModel.footballPlayerNames
                .filter {    $0.localizedCaseInsensitiveContains(query) &&
                    
                    $0.lowercased() != query.lowercased()
                    
                }
                .sorted()
                .prefix(8)
        )
    }
    
    private let countries = [
        "Arjantin", "Arnavutluk", "Avustralya", "Avusturya", "Azerbaycan",
        "Belçika", "Bosna Hersek", "Brezilya", "Bulgaristan",
        "Kanada", "Şili", "Kolombiya", "Kosta Rika",
        "Hırvatistan", "Çekya", "Danimarka",
        "Mısır", "Ekvador",
        "İngiltere", "Estonya",
        "Finlandiya", "Fransa",
        "Gana", "Gürcistan", "Yunanistan",
        "Macaristan", "İzlanda", "Hindistan",
        "İran", "İrlanda", "İsrail", "İtalya",
        "Fildişi Sahili",
        "Jamaika", "Japonya",
        "Kamerun", "Kazakistan", "Kenya",
        "Güney Kore", "Kuzey Kore",
        "Letonya", "Litvanya",
        "Meksika", "Fas",
        "Hollanda", "Yeni Zelanda", "Nijerya", "Norveç",
        "Panama", "Paraguay", "Peru", "Polonya", "Portekiz",
        "Katar",
        "Romanya", "Rusya",
        "İskoçya", "Senegal", "Sırbistan", "Slovakya", "Slovenya",
        "Güney Afrika",
        "İspanya", "İsveç", "İsviçre",
        "Tunus", "Türkiye",
        "Ukrayna", "Amerika Birleşik Devletleri", "Uruguay",
        "Özbekistan",
        "Venezuela",
        "Galler","Kosova"
    ]
    
    private var filteredCountries: [String] {
        let query = input.country.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if query.count < 3 {
            return []
        }
        
        return Array(
            countries.filter {
                $0.localizedCaseInsensitiveContains(query) &&
                $0.compare(query, options: .caseInsensitive) != .orderedSame
            }
                .prefix(6)
        )
    }
    
    var body: some View {
        ZStack {
            backgroundView
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    headerSection
                    entryCard
                    bottomButton
                }
                .padding(.horizontal, 22)
                .padding(.top, 26)
                .padding(.bottom, 30)
            }
        }
        .onTapGesture {
            hideKeyboard()
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .alert("Eksik Bilgi", isPresented: $showAlert) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text("Lütfen tüm alanları doldur.")
        }
        .navigationDestination(isPresented: $goToGuessScreen) {
            GuessView()
                .environmentObject(gameViewModel)
                .environmentObject(settingsVM)
        }
    }
    
    private var backgroundView: some View {
        LinearGradient(
            colors: [
                Color(red: 0.07, green: 0.09, blue: 0.16),
                Color(red: 0.10, green: 0.18, blue: 0.28),
                Color(red: 0.04, green: 0.32, blue: 0.22)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        .overlay {
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 240, height: 240)
                .blur(radius: 20)
                .offset(x: -140, y: -280)
            
            Circle()
                .fill(Color.green.opacity(0.15))
                .frame(width: 280, height: 280)
                .blur(radius: 30)
                .offset(x: 160, y: 280)
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.12))
                    .frame(width: 82, height: 82)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    )
                
                Image(systemName: "soccerball")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(.white)
            }
            
            Text("Futbolcuyu Oluştur")
                .font(.system(size: 31, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            Text("\(gameViewModel.selectorPlayer?.name ?? "") gizlice futbolcuyu belirlesin")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.82))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
        }
        .padding(.top, 8)
    }
    
    private var entryCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Gizli Oyuncu Bilgileri")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            playerNameAutocompleteField
            
            customLeaguePicker(
                title: "Lig",
                selection: $input.league
            )
            
            customTeamPicker(
                title: "Takım",
                selectedLeague: input.league,
                selection: $input.team
            )
        
            countryAutocompleteField
            
            customOptionalPicker(
                title: "Mevki",
                placeholder: "Mevki seç",
                selection: $input.position,
                values: Position.allCases
            )
            
            customOptionalPicker(
                title: "Yaş Aralığı",
                placeholder: "Yaş aralığı seç",
                selection: $input.ageRange,
                values: AgeRange.allCases
            )
        }
        .padding(18)
        .background(Color.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .onChange(of: input.league) { _, _ in
            input.team = nil
        }
    }
    
    private var playerNameAutocompleteField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Oyuncu Adı")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            TextField("Örn: Kevin De Bruyne", text: $input.name)
                .padding()
                .background(Color.white.opacity(0.10))
                .foregroundStyle(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            
            if !filteredSecretPlayerNames.isEmpty {
                VStack(spacing: 0) {
                    ForEach(filteredSecretPlayerNames, id: \.self) { playerName in
                        Button {
                            input.name = playerName
                            hideKeyboard()
                        } label: {
                            HStack {
                                Text(playerName)
                                    .foregroundStyle(.white)
                                Spacer()
                            }
                            .padding()
                            .background(Color.white.opacity(0.08))
                        }
                        
                        if playerName != filteredSecretPlayerNames.last {
                            Divider().background(Color.white.opacity(0.10))
                        }
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }
    private func customOptionalPicker<T: Hashable & CaseIterable & Identifiable & RawRepresentable>(
        title: String,
        placeholder: String,
        selection: Binding<T?>,
        values: T.AllCases
    ) -> some View where T.RawValue == String {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            Picker(title, selection: selection) {
                Text(placeholder).tag(nil as T?)
                
                ForEach(Array(values), id: \.id) { item in
                    Text(item.rawValue).tag(Optional(item))
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.white.opacity(0.10))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
    
    private var bottomButton: some View {
        Button {
            if isFormValid {
                gameViewModel.saveSecretFootballer(input)
                goToGuessScreen = true
            } else {
                showAlert = true
            }
        } label: {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                Text("Kaydet ve Tahmine Geç")
                    .fontWeight(.semibold)
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
    
    private var isFormValid: Bool {
        !input.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        input.league != nil &&
        input.team != nil &&
        !input.country.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        input.position != nil &&
        input.ageRange != nil
    }
    
    private func customTeamPicker(
        title: String,
        selectedLeague: League?,
        selection: Binding<Team?>
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            Picker(title, selection: selection) {
                Text("Takım seç").tag(nil as Team?)
                
                if let league = selectedLeague {
                    ForEach(league.teams) { team in
                        Text(team.name).tag(Optional(team))
                    }
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.white.opacity(0.10))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
    private func customLeaguePicker(
        title: String,
        selection: Binding<League?>
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            Picker(title, selection: selection) {
                Text("Lig seç").tag(nil as League?)
                
                ForEach(FootballData.topFiveLeagues) { league in
                    Text(league.name).tag(Optional(league))
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.white.opacity(0.10))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
    private var countryAutocompleteField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ülke")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            TextField("Örn: Belçika", text: $input.country)
                .padding()
                .background(Color.white.opacity(0.10))
                .foregroundStyle(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            
            if !filteredCountries.isEmpty {
                VStack(spacing: 0) {
                   
                    ForEach(filteredCountries, id: \.self) { country in
                        Button {
                            input.country = country
                        } label: {
                            HStack {
                                Text(country)
                                    .foregroundStyle(.white)
                                Spacer()
                            }
                            .padding()
                            .background(Color.white.opacity(0.08))
                        }
                        
                        if country != filteredCountries.last {
                            Divider()
                                .background(Color.white.opacity(0.10))
                        }
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }
    private func customTextField(title: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            TextField(placeholder, text: text)
                .padding()
                .background(Color.white.opacity(0.10))
                .foregroundStyle(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
    
    private func customPicker<T: Hashable & CaseIterable & Identifiable & RawRepresentable>(
        title: String,
        selection: Binding<T>,
        values: T.AllCases
    ) -> some View where T.RawValue == String {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            Picker(title, selection: selection) {
                ForEach(Array(values), id: \.id) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.white.opacity(0.10))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}



struct GuessIntroView: View {
    @EnvironmentObject var gameViewModel: GameViewModel
    @EnvironmentObject var settingsVM: SettingsViewModel
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.07, green: 0.09, blue: 0.16),
                    Color(red: 0.10, green: 0.18, blue: 0.28),
                    Color(red: 0.04, green: 0.32, blue: 0.22)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 18) {
                Image(systemName: "questionmark.circle.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.white)
                
                Text("Tahmin Ekranı")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                
                Text("Gizli futbolcu başarıyla kaydedildi.")
                    .foregroundStyle(.white.opacity(0.8))
                
                Text("Oyuncu Seçen: \(gameViewModel.selectorPlayer?.name ?? "-")")
                    .foregroundStyle(.white.opacity(0.8))
                
                Text("Tahmin Yapacaklar: \(gameViewModel.guesserNamesText)")
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}



struct GuessView: View {
    
    private var filteredGuessPlayerNames: [String] {
        let query = directNameGuessText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard query.count >= 3 else { return [] }
        
        return Array(
            gameViewModel.footballPlayerNames
                .filter {
                    $0.localizedCaseInsensitiveContains(query) &&
                    $0.lowercased() != query.lowercased()
                }
                .prefix(8)
        )
    }
    
    @State private var showTurnTransition = false
    @State private var upcomingPlayerName = ""
    
    @State private var goToNextTurnIntro = false
    @State private var goToScoreboard = false
        
    @State private var activeCategory: GuessCategory?
    
    @EnvironmentObject var gameViewModel: GameViewModel
    @EnvironmentObject var settingsVM: SettingsViewModel
    
    @State private var selectedCategory: GuessCategory = .league
    
    @State private var selectedLeagueGuess: League?
    @State private var selectedTeamGuess: Team?
    @State private var selectedAgeGuess: AgeRange?
    @State private var selectedPositionGuess: Position?
    @State private var countryGuessText: String = ""
    
    
    
    private func resetAllInputs() {
        selectedLeagueGuess = nil
        selectedTeamGuess = nil
        selectedPositionGuess = nil
        selectedAgeGuess = nil
        countryGuessText = ""
        activeCategory = nil
    }
    private func activateCategory(_ category: GuessCategory) {
        activeCategory = category
        
        if category != .league && !isCategoryLocked(.league) {
            selectedLeagueGuess = nil
        }
        
        if category != .team && !isCategoryLocked(.team) {
            selectedTeamGuess = nil
        }
        
        if category != .country && !isCategoryLocked(.country) {
            countryGuessText = ""
        }
        
        if category != .position && !isCategoryLocked(.position) {
            selectedPositionGuess = nil
        }
        
        if category != .age && !isCategoryLocked(.age) {
            selectedAgeGuess = nil
        }
    }
    private var selectedGuessCategory: GuessCategory? {
        activeCategory
    }
    
    private var selectedGuessValue: String {
        switch activeCategory {
        case .league:
            return selectedLeagueGuess?.name ?? ""
        case .team:
            return selectedTeamGuess?.name ?? ""
        case .country:
            return countryGuessText
        case .position:
            return selectedPositionGuess?.rawValue ?? ""
        case .age:
            return selectedAgeGuess?.rawValue ?? ""
        case .none, .name:
            return ""
        }
    }
    private let countries = [
        "Arjantin", "Arnavutluk", "Avustralya", "Avusturya", "Azerbaycan",
        "Belçika", "Bosna Hersek", "Brezilya", "Bulgaristan",
        "Kanada", "Şili", "Kolombiya", "Kosta Rika",
        "Hırvatistan", "Çekya", "Danimarka",
        "Mısır", "Ekvador",
        "İngiltere", "Estonya",
        "Finlandiya", "Fransa",
        "Gana", "Gürcistan", "Yunanistan",
        "Macaristan", "İzlanda", "Hindistan",
        "İran", "İrlanda", "İsrail", "İtalya",
        "Fildişi Sahili",
        "Jamaika", "Japonya",
        "Kamerun", "Kazakistan", "Kenya",
        "Güney Kore", "Kuzey Kore",
        "Letonya", "Litvanya",
        "Meksika", "Fas",
        "Hollanda", "Yeni Zelanda", "Nijerya", "Norveç",
        "Panama", "Paraguay", "Peru", "Polonya", "Portekiz",
        "Katar",
        "Romanya", "Rusya",
        "İskoçya", "Senegal", "Sırbistan", "Slovakya", "Slovenya",
        "Güney Afrika",
        "İspanya", "İsveç", "İsviçre",
        "Tunus", "Türkiye",
        "Ukrayna", "Amerika Birleşik Devletleri", "Uruguay",
        "Özbekistan",
        "Venezuela",
        "Galler","Kosova"
    ]
    
    private var filteredCountries: [String] {
        let query = countryGuessText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if query.count < 3 {
            return []
        }
        
        return Array(
            countries.filter {
                $0.localizedCaseInsensitiveContains(query) &&
                $0.compare(query, options: .caseInsensitive) != .orderedSame
            }
                .prefix(6)
        )
    }
    
    private var categoryGuessValue: String {
        switch selectedCategory {
        case .league:
            return selectedLeagueGuess?.name ?? ""
        case .team:
            return selectedTeamGuess?.name ?? ""
        case .country:
            return countryGuessText
        case .position:
            return selectedPositionGuess?.rawValue ?? ""
        case .age:
            return selectedAgeGuess?.rawValue ?? ""
        case .name:
            return ""
        }
    }
    
    private func resetCategoryInputs() {
        selectedLeagueGuess = nil
        selectedTeamGuess = nil
        selectedPositionGuess = nil
        selectedAgeGuess = nil
        countryGuessText = ""
    }
    
    
    
    private var allTeams: [Team] {
        FootballData.topFiveLeagues.flatMap { $0.teams }
    }
    
    @State private var guessText: String = ""
    @State private var directNameGuessText: String = ""
    
    var body: some View {
        ZStack {
            backgroundView
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    headerSection
                    turnInfoCard
                    livesCard
                    categoryGuessCard
                    guessesHistoryCard
                    if !gameViewModel.roundEnded {
                        nameGuessCard

                    }
                    
                    if gameViewModel.roundEnded {
                        roundEndCard
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 26)
                .padding(.bottom, 30)
            }
            
            if showTurnTransition {
                turnTransitionOverlay
                    .transition(.opacity)
            }
        }
        .onTapGesture {
            hideKeyboard()
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
    
    private var backgroundView: some View {
        LinearGradient(
            colors: [
                Color(red: 0.07, green: 0.09, blue: 0.16),
                Color(red: 0.10, green: 0.18, blue: 0.28),
                Color(red: 0.04, green: 0.32, blue: 0.22)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        .overlay {
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 240, height: 240)
                .blur(radius: 20)
                .offset(x: -140, y: -280)
            
            Circle()
                .fill(Color.green.opacity(0.15))
                .frame(width: 280, height: 280)
                .blur(radius: 30)
                .offset(x: 160, y: 280)
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 10) {
            Image(systemName: "questionmark.circle.fill")
                .font(.system(size: 42))
                .foregroundStyle(.white)
            
            Text("Tahmin Ekranı")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            Text("Sıradaki oyuncu istediği kategoriden tahmin yapabilir")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.82))
                .multilineTextAlignment(.center)
        }
    }
    
    private var turnInfoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tur Bilgisi")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            infoRow(title: "Şu An Tahmin Sırası", value: gameViewModel.currentGuesser?.name ?? "-")
            infoRow(title: "Round", value: "\(gameViewModel.currentRound)")
        }
        .padding(18)
        .background(Color.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    
    private var livesCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Oyuncuların Kalan Hakları")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            ForEach(gameViewModel.guesserPlayers) { player in
                HStack {
                    Text(player.name)
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Text("\(gameViewModel.remainingLife(for: player.id)) hak")
                        .fontWeight(.semibold)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding(12)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    private var categoryGuessCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Kategori Tahmini")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            leagueGuessSection
            teamGuessSection
            countryGuessSection
            positionGuessSection
            ageGuessSection
            
            Button {
                guard let category = selectedGuessCategory else { return }
                
                let previousPlayerID = gameViewModel.currentGuesser?.id
                let value = selectedGuessValue.trimmingCharacters(in: .whitespacesAndNewlines)
                
                let isCorrect = gameViewModel.checkGuess(category: category, value: value)
                
                gameViewModel.submitGuess(category: category, value: value)
                
                if isCorrect {
                    activeCategory = nil
                } else {
                    resetOnlyActiveInput(for: category)
                }
                
                let nextPlayerID = gameViewModel.currentGuesser?.id
                
                if !gameViewModel.roundEnded,
                   let previousPlayerID,
                   let nextPlayerID,
                   previousPlayerID != nextPlayerID,
                   let nextPlayer = gameViewModel.currentGuesser {
                    showNextTurnAnimation(for: nextPlayer.name)
                }
            } label: {
                HStack {
                    Image(systemName: "paperplane.fill")
                    Text("Tahmini Gönder")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .disabled(
                gameViewModel.roundEnded ||
                gameViewModel.currentGuesser == nil ||
                selectedGuessCategory == nil ||
                selectedGuessValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            )
            .opacity(
                (gameViewModel.roundEnded ||
                 gameViewModel.currentGuesser == nil ||
                 selectedGuessCategory == nil ||
                 selectedGuessValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) ? 0.5 : 1
            )
        }
        .navigationDestination(isPresented: $goToNextTurnIntro) {
            TurnOwnerIntroView()
                .environmentObject(gameViewModel)
                .environmentObject(settingsVM)
        }
        .navigationDestination(isPresented: $goToScoreboard) {
            ScoreboardView()
                .environmentObject(gameViewModel)
                .environmentObject(settingsVM)
        }
        .padding(18)
        .background(Color.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    
    
    private var nameGuessCard: some View {
        
        VStack(alignment: .leading, spacing: 14) {
            Text("Oyuncu Adını Tahmin Et")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            nameGuessAutocompleteField
            
            Button {
                let previousPlayerID = gameViewModel.currentGuesser?.id
                
                gameViewModel.submitGuess(category: .name, value: directNameGuessText)
                directNameGuessText = ""
                hideKeyboard()
                
                let nextPlayerID = gameViewModel.currentGuesser?.id
                
                if !gameViewModel.roundEnded,
                   let previousPlayerID,
                   let nextPlayerID,
                   previousPlayerID != nextPlayerID,
                   let nextPlayer = gameViewModel.currentGuesser {
                    showNextTurnAnimation(for: nextPlayer.name)
                }
            }label: {
                HStack {
                    Image(systemName: "bolt.fill")
                    Text("Oyuncu Adı Tahmini Yap")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    LinearGradient(
                        colors: [Color.red.opacity(0.85), Color.orange.opacity(0.85)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .disabled(gameViewModel.roundEnded || gameViewModel.currentGuesser == nil)
            .opacity((gameViewModel.roundEnded || gameViewModel.currentGuesser == nil) ? 0.5 : 1)
        }
        .padding(18)
        .background(Color.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    private var nameGuessAutocompleteField: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Oyuncu adını yaz", text: $directNameGuessText)
                .padding()
                .background(Color.white.opacity(0.10))
                .foregroundStyle(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            
            if !filteredGuessPlayerNames.isEmpty {
                VStack(spacing: 0) {
                    ForEach(filteredGuessPlayerNames, id: \.self) { playerName in
                        Button {
                            directNameGuessText = playerName
                            hideKeyboard()
                        } label: {
                            HStack {
                                Text(playerName)
                                    .foregroundStyle(.white)
                                Spacer()
                            }
                            .padding()
                            .background(Color.white.opacity(0.08))
                        }
                        
                        if playerName != filteredGuessPlayerNames.last {
                            Divider().background(Color.white.opacity(0.10))
                        }
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }
    
    private var guessesHistoryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Yapılan Tahminler")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            if currentGuesses.isEmpty {
                Text("Henüz tahmin yapılmadı.")
                    .foregroundStyle(.white.opacity(0.72))
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)
            } else {
                ForEach(currentGuesses) { guess in
                    guessHistoryRow(guess)
                }
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    
    private func resetOnlyActiveInput(for category: GuessCategory) {
        
        switch category {
            
        case .league:
            selectedLeagueGuess = nil
        case .team:
            selectedTeamGuess = nil
        case .country:
            countryGuessText = ""
        case .position:
            selectedPositionGuess = nil
        case .age:
            selectedAgeGuess = nil
        case .name:
            break
        }
        activeCategory = nil
    }
    
    private var leagueGuessSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader(title: "Lig Seç", category: .league)
            
            Picker("Lig Seç", selection: $selectedLeagueGuess) {
                Text("Lig seç").tag(nil as League?)
                ForEach(FootballData.topFiveLeagues) { league in
                    Text(league.name).tag(Optional(league))
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(sectionBackground(for: .league))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(sectionBorder(for: .league), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .disabled(isCategoryLocked(.league))
            .onChange(of: selectedLeagueGuess) { _, newValue in
                guard newValue != nil, !isCategoryLocked(.league) else { return }
                activateCategory(.league)
            }
        }
    }
    private func isCategoryLocked(_ category: GuessCategory) -> Bool {
        gameViewModel.solvedCategories.contains(category)
    }
    
    private func sectionHeader(title: String, category: GuessCategory) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            Spacer()
            
            if isCategoryLocked(category) {
                Label("Bulundu", systemImage: "checkmark.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.green)
            } else if activeCategory == category {
                Text("Seçili")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.yellow)
            }
        }
    }
    
    private func sectionBackground(for category: GuessCategory) -> Color {
        if isCategoryLocked(category) {
            return Color.green.opacity(0.20)
        } else if activeCategory == category {
            return Color.yellow.opacity(0.18)
        } else {
            return Color.white.opacity(0.10)
        }
    }
    
    private func sectionBorder(for category: GuessCategory) -> Color {
        if isCategoryLocked(category) {
            return Color.green.opacity(0.45)
        } else if activeCategory == category {
            return Color.yellow.opacity(0.45)
        } else {
            return Color.white.opacity(0.12)
        }
    }
    private var ageGuessSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader(title: "Yaş Aralığı Seç", category: .age)
            
            Picker("Yaş Aralığı Seç", selection: $selectedAgeGuess) {
                Text("Yaş seç").tag(nil as AgeRange?)
                
                ForEach(AgeRange.allCases) { age in
                    Text(age.rawValue).tag(Optional(age))
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(sectionBackground(for: .age))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(sectionBorder(for: .age), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .disabled(isCategoryLocked(.age))
            .onChange(of: selectedAgeGuess) { _, newValue in
                guard newValue != nil, !isCategoryLocked(.age) else { return }
                activateCategory(.age)
            }
        }
    }
    private var positionGuessSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader(title: "Mevki Seç", category: .position)
            
            Picker("Mevki Seç", selection: $selectedPositionGuess) {
                Text("Mevki seç").tag(nil as Position?)
                
                ForEach(Position.allCases) { position in
                    Text(position.rawValue).tag(Optional(position))
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(sectionBackground(for: .position))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(sectionBorder(for: .position), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .disabled(isCategoryLocked(.position))
            .onChange(of: selectedPositionGuess) { _, newValue in
                guard newValue != nil, !isCategoryLocked(.position) else { return }
                activateCategory(.position)
            }
        }
    }
    private var countryGuessSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader(title: "Ülke Yaz", category: .country)
            
            TextField("En az 3 harf yaz", text: $countryGuessText)
                .padding()
                .background(sectionBackground(for: .country))
                .foregroundStyle(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(sectionBorder(for: .country), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .disabled(isCategoryLocked(.country))
                .onChange(of: countryGuessText) { _, newValue in
                    guard !newValue.isEmpty, !isCategoryLocked(.country) else { return }
                    activateCategory(.country)
                }
            
            if activeCategory == .country && !filteredCountries.isEmpty && !isCategoryLocked(.country) {
                VStack(spacing: 0) {
                    ForEach(filteredCountries, id: \.self) { country in
                        Button {
                            countryGuessText = country
                            activateCategory(.country)
                        } label: {
                            HStack {
                                Text(country)
                                    .foregroundStyle(.white)
                                Spacer()
                            }
                            .padding()
                            .background(Color.white.opacity(0.08))
                        }
                        
                        if country != filteredCountries.last {
                            Divider().background(Color.white.opacity(0.10))
                        }
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }
   
    private var teamGuessSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader(title: "Takım Seç", category: .team)
            
            Picker("Takım Seç", selection: $selectedTeamGuess) {
                Text("Takım seç").tag(nil as Team?)
                ForEach(allTeams, id: \.id) { team in
                    Text(team.name).tag(Optional(team))
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(sectionBackground(for: .team))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(sectionBorder(for: .team), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .disabled(isCategoryLocked(.team))
            .onChange(of: selectedTeamGuess) { _, newValue in
                guard newValue != nil, !isCategoryLocked(.team) else { return }
                activateCategory(.team)
            }
        }
    }
    
    private var currentGuesses: [Guess] {
        gameViewModel.guessesForCurrentTurn()
    }
    private var customTeamGuessPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Takım Seç")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            Picker("Takım Seç", selection: $selectedTeamGuess) {
                Text("Takım seç").tag(nil as Team?)
                
                ForEach(allTeams, id: \.id) { team in
                    Text(team.name).tag(Optional(team))
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.white.opacity(0.10))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
    
    private func showNextTurnAnimation(for playerName: String) {
        upcomingPlayerName = playerName
        
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            showTurnTransition = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeOut(duration: 0.25)) {
                showTurnTransition = false
            }
        }
    }
    
    private var countryGuessField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ülke")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            TextField("En az 3 harf yaz", text: $countryGuessText)
                .padding()
                .background(Color.white.opacity(0.10))
                .foregroundStyle(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            
            if !filteredCountries.isEmpty {
                VStack(spacing: 0) {
                    ForEach(filteredCountries, id: \.self) { country in
                        Button {
                            countryGuessText = country
                        } label: {
                            HStack {
                                Text(country)
                                    .foregroundStyle(.white)
                                Spacer()
                            }
                            .padding()
                            .background(Color.white.opacity(0.08))
                        }
                        
                        if country != filteredCountries.last {
                            Divider().background(Color.white.opacity(0.10))
                        }
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }
    
    private func customEnumPicker<T: Hashable & CaseIterable & Identifiable & RawRepresentable>(
        title: String,
        selection: Binding<T>,
        values: T.AllCases
    ) -> some View where T.RawValue == String {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            Picker(title, selection: selection) {
                ForEach(Array(values), id: \.id) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.white.opacity(0.10))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
    @ViewBuilder
    private var dynamicCategoryInput: some View {
        switch selectedCategory {
        case .league:
            customLeagueGuessPicker
            
        case .team:
            customTeamGuessPicker
            
        case .country:
            countryGuessField
            
        case .position:
            customOptionalEnumPicker(
                title: "Mevki Seç",
                placeholder: "Mevki seç",
                selection: $selectedPositionGuess,
                values: Position.allCases
            )
            
        case .age:
            customOptionalEnumPicker(
                title: "Yaş Aralığı Seç",
                placeholder: "Yaş aralığı seç",
                selection: $selectedAgeGuess,
                values: AgeRange.allCases
            )
            
        case .name:
            EmptyView()
        }
    }
    
    private func customOptionalEnumPicker<T: Hashable & CaseIterable & Identifiable & RawRepresentable>(
        title: String,
        placeholder: String,
        selection: Binding<T?>,
        values: T.AllCases
    ) -> some View where T.RawValue == String {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            Picker(title, selection: selection) {
                Text(placeholder).tag(nil as T?)
                
                ForEach(Array(values), id: \.id) { item in
                    Text(item.rawValue).tag(Optional(item))
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.white.opacity(0.10))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
    
    private var customLeagueGuessPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Lig Seç")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            
            Picker("Lig Seç", selection: $selectedLeagueGuess) {
                Text("Lig seç").tag(nil as League?)
                
                ForEach(FootballData.topFiveLeagues) { league in
                    Text(league.name).tag(Optional(league))
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.white.opacity(0.10))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
    
    private func guessHistoryRow(_ guess: Guess) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(gameViewModel.playerName(for: guess.byPlayerID))
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                
                Text("\(guess.category.rawValue): \(guess.value)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white.opacity(0.92))
            }
            
            Spacer()
            
            Image(systemName: guess.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(.white)
        }
        .padding(14)
        .background(guess.isCorrect ? Color.green.opacity(0.28) : Color.red.opacity(0.28))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    guess.isCorrect ? Color.green.opacity(0.5) : Color.red.opacity(0.5),
                    lineWidth: 1
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
    
    private var roundEndCard: some View {
        VStack(spacing: 14) {
            VStack(spacing: 8) {
                
                
                Text("Tur Sona Erdi")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                
                if let winnerID = gameViewModel.roundWinnerID {
                    Text("Doğru tahmini yapan: \(gameViewModel.playerName(for: winnerID))")
                        .foregroundStyle(.white.opacity(0.9))
                } else {
                    Text("Bu tur kimse doğru oyuncuyu bulamadı.")
                        .foregroundStyle(.white.opacity(0.9))
                }
                
                Text("Tahmin Edilen Oyuncu: \(gameViewModel.currentSecretFootballer.name)")
                    .foregroundStyle(.white)
            }
                Button {
                    gameViewModel.moveToNextTurn()
                    
                    if gameViewModel.gameFinished {
                        goToScoreboard = true
                    } else {
                        goToNextTurnIntro = true
                    }
                } label: {
                    HStack {
                        Image(systemName: gameViewModel.isLastTurnOfGame ? "trophy.fill" : "arrow.right.circle.fill")
                        Text(gameViewModel.isLastTurnOfGame ? "Puan Durumuna Geç" : "Sonraki Tura Geç")
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
        }
        .padding(18)
        .background(Color.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.white.opacity(0.72))
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
        }
    }
    
    private var turnTransitionOverlay: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
            
            VStack(spacing: 14) {
                Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(.white)
                
                Text("Tahmin Sırası")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                
                Text(upcomingPlayerName)
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 30)
            .background(.ultraThinMaterial.opacity(0.9))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(radius: 20)
            .scaleEffect(showTurnTransition ? 1 : 0.85)
            .opacity(showTurnTransition ? 1 : 0)
            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: showTurnTransition)
        }
    }
    
}
    
