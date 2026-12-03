//
//  RoundAddButton.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import SwiftUI

struct RoundAddButton: View {
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(AppFont.headline)
                .foregroundStyle(Color(.ink))
                .frame(width: AppToken.roundButtonSize, height: AppToken.roundButtonSize)
                .background(Color(.brand), in: .circle)
                .frame(width: AppToken.minimumTapSize, height: AppToken.minimumTapSize)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}
