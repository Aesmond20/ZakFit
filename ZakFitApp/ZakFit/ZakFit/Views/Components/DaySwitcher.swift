//
//  DaySwitcher.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct DaySwitcher: View {
    let title: String
    var subtitle: String? = nil
    let canGoForward: Bool
    var previousLabel = "Jour précédent"
    var nextLabel = "Jour suivant"
    let onPrevious: () -> Void
    let onNext: () -> Void

    var body: some View {
        HStack {
            arrow("chevron.left", label: previousLabel, action: onPrevious)
            Spacer()
            VStack(spacing: AppToken.Primitive.spacing05) {
                Text(title)
                    .font(AppFont.headline)
                    .foregroundStyle(Color(.ink))
                if let subtitle {
                    Text(subtitle)
                        .font(AppFont.footnote)
                        .foregroundStyle(Color(.textSecondary))
                }
            }
            Spacer()
            arrow("chevron.right", label: nextLabel, action: onNext)
                .disabled(!canGoForward)
                .opacity(canGoForward ? 1 : AppToken.disabledOpacity)
        }
    }

    private func arrow(_ systemImage: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(AppFont.subheadline.weight(.semibold))
                .foregroundStyle(Color(.ink))
                .frame(width: AppToken.roundButtonSize, height: AppToken.roundButtonSize)
                .background(Color(.card), in: .circle)
                .frame(width: AppToken.minimumTapSize, height: AppToken.minimumTapSize)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
