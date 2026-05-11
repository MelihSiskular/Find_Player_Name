//
//  ScoreboardView.swift
//  Find Me
//
//  Created by Melih Şişkular on 24.04.2026.
//

import SwiftUI



struct ScoreboardView: View {
    @EnvironmentObject var gameViewModel: GameViewModel
    @EnvironmentObject var settingsVM: SettingsViewModel
    @EnvironmentObject var resetter: NavigationResetter
    
    @State private var showRows = false
    
    var sortedPlayers: [PartyPlayer] {
        gameViewModel.players.sorted { $0.score > $1.score }
    }
    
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
                    VStack(spacing: 12) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 42))
                            .foregroundStyle(.yellow)
                        
                        Text("Oyun Bitti")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        
                        Text("Puan Durumu")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.white.opacity(0.82))
                    }
                    
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(Array(sortedPlayers.enumerated()), id: \.element.id) { index, player in
                            HStack {
                                Text("\(index + 1).")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                
                                Text(player.name)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(.white)
                                
                                Spacer()
                                
                                Text("\(player.score) puan")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(.white.opacity(0.9))
                            }
                            .padding()
                            .background(Color.white.opacity(index == 0 ? 0.16 : 0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .offset(y: showRows ? 0 : -30)
                            .opacity(showRows ? 1 : 0)
                            .animation(
                                .spring(response: 0.55, dampingFraction: 0.78)
                                .delay(Double(index) * 0.15),
                                value: showRows
                            )
                        }
                    }
                    .padding(18)
                    .background(Color.white.opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                                    
                    Button {
                        gameViewModel.resetGame()
                        
                        var t = Transaction()
                        t.disablesAnimations = true
                        
                        withTransaction(t) {
                            resetter.token = UUID()   // 🔥 root’a reset
                        }
                        
                    } label: {
                        HStack {
                            Image(systemName: "house.fill")
                            Text("Ana Ekrana Dön")
                                .fontWeight(.semibold)
                        }
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 26)
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            showRows = false
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                showRows = true
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}
