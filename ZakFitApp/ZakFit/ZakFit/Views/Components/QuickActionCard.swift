//
//  QuickActionCard.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct QuickActionCard: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading) {
                Image(systemName: systemImage)
                    .font(AppFont.headline)
                    .foregroundStyle(Color(.ink))
                    .frame(width: AppToken.iconTileSize, height: AppToken.iconTileSize)
                    .background(Color(.brand), in: .circle)
                Spacer(minLength: AppToken.stackSpacing)
                Text(title)
                    .font(AppFont.headline)
                    .foregroundStyle(Color(.ink))
                    .multilineTextAlignment(.leading)
            }
            .padding(AppToken.cardPadding)
            .frame(maxWidth: .infinity, minHeight: AppToken.quickActionHeight, alignment: .topLeading)
            .background(Color(.card), in: .rect(cornerRadius: AppToken.cardCornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
