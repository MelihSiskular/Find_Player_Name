//
//  HomeView.swift
//  Find Me
//
//  Created by Melih Şişkular on 19.04.2026.
//

import SwiftUI




struct HomeView: View {    
    @EnvironmentObject var settingsVM: SettingsViewModel
    @EnvironmentObject var gameViewModel: GameViewModel
    
    @State private var navigateToSettings = false
    @State private var navigateToGame = false

    
    var body: some View {
        NavigationStack {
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
                
                VStack(spacing: 28) {
                    Spacer()
                    
                    VStack(spacing: 8) {
                        
                            
                        Image(systemName: "soccerball.inverse")
                                .font(.system(size: 42, weight: .semibold))
                                .foregroundStyle(.white)
                                                
                        Text("Futbolcu Tahmin")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        
                        Text("Arkadaşlarınla aynı masada oynayabileceğin hızlı, eğlenceli ve rekabetçi futbol oyunu")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.white.opacity(0.82))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                            .lineLimit(2)
                            .frame(height: 40)
                        
                    }
                    
                    VStack(spacing: 16) {
                        infoCard
                        
                        VStack(spacing: 14) {
                            Button {
                                navigateToGame.toggle()
                            } label: {
                                HStack {
                                    Image(systemName: "play.fill")
                                    Text("Oyuna Başla")
                                        .fontWeight(.semibold)
                                }
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .frame(height: 58)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            }
                            
                            Button {
                                navigateToSettings.toggle()
                            } label: {
                                HStack {
                                    Image(systemName: "slider.horizontal.3")
                                    Text("Oyun Ayarları")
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
                    .padding(.horizontal, 22)
                    
                    
                    
                    Text("Her tur yeni bir futbolcu, yeni bir tahmin")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.65))
                        .padding(.bottom, 10)
                    
                    Spacer()
                }
            }
            .navigationDestination(isPresented: $navigateToSettings) {
                FootballGuessSettingsView()
            }
            .navigationDestination(isPresented: $navigateToGame) {
                PlayerNamesView()
            }
        }
    }
    
    
    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Nasıl oynanır?")
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            VStack(spacing: 12) {
                homeRow(icon: "person.3.fill", title: "Oyuncuları Belirle", subtitle: "Kaç kişi oynayacaksa ekle")
                homeRow(icon: "arrow.triangle.2.circlepath", title: "Round Sayısını Seç", subtitle: "Herkes sırayla futbolcu belirlesin")
                homeRow(icon: "questionmark.circle.fill", title: "Tahmin Et ve Puan Topla", subtitle: "Az yanlış daha çok puan")
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 2)
            
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    private func homeRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.12))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .foregroundStyle(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                
                Text(subtitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.72))
            }
            
            Spacer()
        }
    }
}




