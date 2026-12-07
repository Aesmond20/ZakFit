//
//  SaveActivityRequest.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

/// POST /activities et PUT /activities/:activityID
struct SaveActivityRequest: Encodable {
    let activityTypeID: UUID
    let durationMin: Int
    let caloriesBurned: Int?
    let performedAt: Date
}
