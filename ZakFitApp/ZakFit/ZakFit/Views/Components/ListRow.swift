//
//  ListRow.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import SwiftUI

struct IconTile: View {
    let systemImage: String
    var size: CGFloat = AppToken.iconTileSize

    var body: some View {
        Image(systemName: systemImage)
            .font(AppFont.headline)
            .foregroundStyle(Color(.ink))
            .frame(width: size, height: size)
            .background(Color(.brandSoft), in: .rect(cornerRadius: AppToken.iconTileCornerRadius, style: .continuous))
            .accessibilityHidden(true)
    }
}

struct ListRow: View {
    enum Style { case row, card }

    var systemImage: String? = nil
    let title: String
    var subtitle: String? = nil
    var value: String? = nil
    var showsChevron = true
    var style: Style = .row
    var subtitleColor = Color(.textSecondary)

    var body: some View {
        HStack(spacing: style == .card ? AppToken.cardPadding : AppToken.stackSpacing) {
            if let systemImage {
                IconTile(
                    systemImage: systemImage,
                    size: style == .card ? AppToken.cardIconTileSize : AppToken.iconTileSize
                )
            }

            VStack(alignment: .leading, spacing: AppToken.Primitive.spacing05) {
                Text(title)
                    .font(style == .card ? AppFont.headline : AppFont.body)
                    .foregroundStyle(Color(.ink))
                if let subtitle {
                    Text(subtitle)
                        .font(AppFont.footnote)
                        .foregroundStyle(subtitleColor)
                }
            }
            .lineLimit(1)

            Spacer(minLength: AppToken.Primitive.spacing2)

            if let value {
                Text(value)
                    .font(AppFont.subheadline)
                    .foregroundStyle(style == .card ? Color(.ink) : Color(.textSecondary))
                    .lineLimit(1)
            }
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(AppFont.footnote.weight(.semibold))
                    .foregroundStyle(Color(.textTertiary))
                    .accessibilityHidden(true)
            }
        }
        .frame(minHeight: AppToken.minimumTapSize)
        .contentShape(.rect)
    }
}
