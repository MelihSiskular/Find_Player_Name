//
//  Resetter.swift
//  Find Me
//
//  Created by Melih Şişkular on 24.04.2026.
//

import Foundation
internal import Combine

final class NavigationResetter: ObservableObject {
    @Published var token = UUID()
}
