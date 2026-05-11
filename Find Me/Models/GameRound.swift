//
//  GameRound.swift
//  Find Me
//
//  Created by Melih Şişkular on 19.04.2026.
//

import Foundation


struct Guess: Identifiable {
    let id = UUID()
    let byPlayerID: UUID
    let category: GuessCategory
    let value: String
    let isCorrect: Bool
}


enum GuessCategory: String, CaseIterable, Identifiable {
    case league = "Lig"
    case team = "Takım"
    case country = "Ülke"
    case position = "Mevki"
    case age = "Yaş"
    case name = "Oyuncu Adı"
    
    var id: String { rawValue }
}

struct Team: Identifiable, Hashable {
    let id = UUID()
    let name: String
}

struct League: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let teams: [Team]
}

enum AgeRange: String, CaseIterable, Identifiable {
    case under20 = "20'den az"
    case between20And22 = "20 - 22"
    case between23And25 = "23 - 25"
    case between26And28 = "26 - 28"
    case between29And31 = "29 - 31"
    case between32And34 = "32 - 34"
    case between35And37 = "35 - 37"
    case over37 = "37'den fazla"
    
    var id: String { rawValue }
}

enum Position: String, CaseIterable, Identifiable {
    case santrafor = "Santrafor"
    case ofansifOrtaSaha = "Ofansif Orta Saha"
    case ortaSaha = "Orta Saha"
    case defansifOrtaSaha = "Defansif Orta Saha"
    case solKanat = "Sol Kanat"
    case sagKanat = "Sağ Kanat"
    case solBek = "Sol Bek"
    case sagBek = "Sağ Bek"
    case stoper = "Stoper"
    case kaleci = "Kaleci"
    
    var id: String { rawValue }
}
