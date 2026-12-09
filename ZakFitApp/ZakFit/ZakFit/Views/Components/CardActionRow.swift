//
//  CardActionRow.swift
//  ZakFit
//
//  Created by Aesmond on 09/12/2026.
//

import SwiftUI

/// Action placée en bas d'une carte, sous un filet : icône orange, libellé et flèche ›.
/// À mettre dans un `NavigationLink` ou un `Button` (style `.plain`).
struct CardActionRow: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: AppToken.stackSpacing) {
            Image(systemName: systemImage)
                .font(AppFont.subheadline.weight(.semibold))
                .foregroundStyle(Color(.brand))
                .accessibilityHidden(true)
            Text(title)
                .font(AppFont.subheadline)
                .foregroundStyle(Color(.ink))
                .lineLimit(1)
            Spacer(minLength: AppToken.Primitive.spacing2)
            Image(systemName: "chevron.right")
                .font(AppFont.footnote.weight(.semibold))
                .foregroundStyle(Color(.textTertiary))
                .accessibilityHidden(true)
        }
        .padding(.vertical, AppToken.listRowVerticalPadding)
        .frame(minHeight: AppToken.minimumTapSize)
        .contentShape(.rect)
    }
}
