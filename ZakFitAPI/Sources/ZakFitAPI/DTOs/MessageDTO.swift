//
//  MessageDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

import Vapor

/// Rappel ou message motivant affiché sur le tableau de bord
struct MessageDTO: Content, Equatable {
    let kind: MessageKind
    let text: String
}
