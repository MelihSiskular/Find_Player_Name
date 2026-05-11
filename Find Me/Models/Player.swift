//
//  Player.swift
//  Find Me
//
//  Created by Melih Şişkular on 19.04.2026.
//

import Foundation

import Foundation

struct PartyPlayer: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var score: Int = 0
}
