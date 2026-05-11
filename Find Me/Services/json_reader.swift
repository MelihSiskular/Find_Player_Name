//
//  json_reader.swift
//  Find Me
//
//  Created by Melih Şişkular on 24.04.2026.
//

import Foundation

final class PlayerNameStore {
    static func loadPlayerNames() -> [String] {
        guard let url = Bundle.main.url(forResource: "football_players", withExtension: "json") else {
            print("football_players.json bulunamadı")
            return []
        }
        
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([String].self, from: data)
        } catch {
            print("football_players.json okunamadı:", error)
            return []
        }
    }
}
