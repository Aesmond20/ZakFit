//
//  Chip.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import SwiftUI

struct Chip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFont.subheadline)
                .foregroundStyle(isSelected ? Color(.card) : Color(.ink))
                .padding(.horizontal, AppToken.chipHorizontalPadding)
                .frame(height: AppToken.chipHeight)
                .background(
                    isSelected ? Color(.ink) : Color(.card),
                    in: .rect(cornerRadius: AppToken.chipCornerRadius, style: .continuous)
                )
                .frame(minHeight: AppToken.minimumTapSize)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
