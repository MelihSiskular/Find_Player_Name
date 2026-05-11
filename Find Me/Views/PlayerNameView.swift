//
//  PlayerNameView.swift
//  Find Me
//
//  Created by Melih Şişkular on 19.04.2026.
//
import SwiftUI

struct PlayerNamesView: View {
    @Environment(\.dismiss) private var dismiss
    
    
    @FocusState private var isInputFocused: Bool

    @EnvironmentObject var settingsVM: SettingsViewModel
    @EnvironmentObject var gameViewModel: GameViewModel
    
    @State private var playerNames: [String] = []
    @State private var goToTurnIntro = false
    @State private var showAlert = false
    @State private var didSetupNames = false
    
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
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    headerSection
                    playersCard
                    buttonsSection
                }
                .padding(.horizontal, 22)
                .padding(.top, 26)
                .padding(.bottom, 30)
            }
        }
        .onTapGesture {
            hideKeyboard()

        }
        .onAppear {
            if !didSetupNames {
                playerNames = Array(
                    repeating: "",
                    count: settingsVM.gameSettings.playerCount
                )
                didSetupNames = true
            }
        }
        .navigationDestination(isPresented: $goToTurnIntro) {
            TurnOwnerIntroView()
                .environmentObject(gameViewModel)
                .environmentObject(settingsVM)
        }
        .alert("Eksik Oyuncu İsmi", isPresented: $showAlert) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text("Lütfen tüm oyuncular için isim gir.")
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
    
    private var headerSection: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.12))
                    .frame(width: 82, height: 82)
                
                Image(systemName: "person.3.fill")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(.white)
            }
            
            Text("Oyuncu İsimleri")
                .font(.system(size: 31, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            Text("\(settingsVM.gameSettings.playerCount) oyuncu için isim gir")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.82))
        }
    }
    
    private var playersCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Katılımcılar")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            ForEach(playerNames.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 8) {
                    Text("Oyuncu \(index + 1)")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    
                    TextField("İsim gir", text: $playerNames[index])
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
        }
        .padding(18)
        .background(Color.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    private var buttonsSection: some View {
        VStack(spacing: 14) {
            Button {
                let cleaned = playerNames.map {
                    $0.trimmingCharacters(in: .whitespacesAndNewlines)
                }
                let valid = cleaned.filter { !$0.isEmpty }
                
                if valid.count == settingsVM.gameSettings.playerCount {
                    gameViewModel.setupPlayers(names: valid)
                    goToTurnIntro = true
                } else {
                    showAlert = true
                }
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Devam Et")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            
            Button {
                dismiss()
            } label: {
                HStack {
                    Image(systemName: "chevron.left")
                    Text("Geri Dön")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(Color.white.opacity(0.10))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
    }
}

#if canImport(UIKit)
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
#endif
