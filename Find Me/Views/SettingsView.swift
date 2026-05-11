//
//  SettingsView.swift
//  Find Me
//
//  Created by Melih Şişkular on 19.04.2026.
//
import SwiftUI

struct FootballGuessSettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject private var viewModel : SettingsViewModel
    @EnvironmentObject private var gmViewModel : GameViewModel

    @State var isSaved = false
    
    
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
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    headerSection
                    
                    settingsCard
                    
                    actionButtons
                }
                .padding(.horizontal, 22)
                .padding(.top, 26)
                .padding(.bottom, 30)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "chevron.left")                        
                    }
                    .foregroundColor(.white)
                }
            }
        }
        .onDisappear {
            if !isSaved {
                viewModel.resetTempValues()
            }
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
                
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(.white)
            }
            
            Text("Oyun Ayarları")
                .font(.system(size: 31, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            Text("Oyunu başlamadan önce kuralları ve tur yapısını belirle")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.82))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
        }
        .padding(.top, 8)
    }
    
    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Temel Ayarlar")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            stepperCard(
                title: "Oyuncu Sayısı",
                subtitle: "Oyuna katılacak kişi sayısı",
                value: $viewModel.tempPlayerCount,
                range: 2...12
            )
            
            stepperCard(
                title: "Round Sayısı",
                subtitle: "Her oyuncu kaç kez futbolcu belirleyecek",
                value: $viewModel.tempRoundCount,
                range: 1...10
            )
            
            stepperCard(
                title: "Tahmin Hakkı",
                subtitle: "Yanlış tahminlerde azalacak hak sayısı",
                value: $viewModel.tempGuessRightCount,
                range: 1...10
            )
            
            VStack(spacing: 14) {
                toggleCard(
                    icon: "xmark.circle",
                    title: "Yanlış isim tahmininde elen",
                    subtitle: "Oyuncu adı yanlışsa turdan çıkar",
                    isOn: $viewModel.tempWrongNameEliminates
                )
                if viewModel.tempWrongNameEliminates {
                    toggleCard(
                        icon: "minus.circle",
                        title: "Elenene eksi puan ver",
                        subtitle: "Tur sonunda ceza puanı uygula",
                        isOn: $viewModel.tempMinusPointForElimination
                    )
                    
                    if viewModel.tempMinusPointForElimination {
                        stepperCard(
                            title: "Ceza Puanı",
                            subtitle: "Elenen oyuncu için eksi puan",
                            value: $viewModel.tempPenaltyPoint,
                            range: 1...10
                        )
                    }
                }
                
            
            }
            
            
            summaryBox
        }
        .padding(18)
        .background(Color.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    private var summaryBox: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Özet")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            VStack(alignment: .leading, spacing: 6) {
                Text("• Toplam tur: \(viewModel.tempPlayerCount * viewModel.tempRoundCount)")
                Text("• Her oyuncu \(viewModel.tempRoundCount) kez futbolcu seçecek")
                Text("• Başlangıç tahmin hakkı: \(viewModel.tempGuessRightCount)")
                Text("• Yanlış isim tahmini: \(viewModel.tempWrongNameEliminates ? "Elenir" : "Hak düşer")")
                Text("• Elenen oyuncudan düşürülen puan: \(viewModel.tempMinusPointForElimination ? "\(viewModel.tempPenaltyPoint)" : "0")")
                Text("• Doğru kategori puanı: \(viewModel.tempCategoryCorrectPoint)")
                Text("• Doğru oyuncu adı puanı: \(viewModel.tempNameCorrectPoint)")
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(.white.opacity(0.82))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white.opacity(0.08))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    
    private var actionButtons: some View {
        VStack(spacing: 14) {
            Button {
                viewModel.saveSettings()
                isSaved = true
                dismiss()
                
            } label: {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Ayarları Kaydet")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            
        }
    }
    
    private func stepperCard(title: String, subtitle: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                    
                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.70))
                }
                
                Spacer()
                
                Text("\(value.wrappedValue)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(minWidth: 36)
            }
            
            HStack(spacing: 12) {
                Button {
                    if value.wrappedValue > range.lowerBound {
                        value.wrappedValue -= 1
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(Color.white.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                
                Button {
                    if value.wrappedValue < range.upperBound {
                        value.wrappedValue += 1
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(Color.white.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.08))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    
    private func toggleCard(icon: String, title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.12))
                    .frame(width: 46, height: 46)
                
                Image(systemName: icon)
                    .foregroundStyle(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                
                Text(subtitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.70))
            }
            
            Spacer()
            
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(.white)
        }
        .padding(16)
        .background(Color.white.opacity(0.08))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

#Preview {
    FootballGuessSettingsView()
}



