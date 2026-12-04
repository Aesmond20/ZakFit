//
//  DashboardMessage.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

/// Rappel ou message motivant
struct DashboardMessage: Decodable, Hashable {
    let kind: MessageKind
    let text: String
}
