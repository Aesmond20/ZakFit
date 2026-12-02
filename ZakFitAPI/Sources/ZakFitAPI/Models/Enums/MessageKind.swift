//
//  MessageKind.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

import Foundation

/// Type de message du tableau de bord
enum MessageKind: String, Codable {
    case reminder
    case motivation
    case encouragement
}
