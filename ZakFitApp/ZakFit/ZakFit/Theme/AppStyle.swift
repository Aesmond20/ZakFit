//
//  AppStyle.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import SwiftUI

extension View {
    func cardStyle() -> some View {
        padding(AppToken.cardPadding)
            .background(Color(.card), in: .rect(cornerRadius: AppToken.cardCornerRadius, style: .continuous))
    }

    func listCardStyle() -> some View {
        padding(.horizontal, AppToken.cardPadding)
            .padding(.vertical, AppToken.listCardVerticalPadding)
            .background(Color(.card), in: .rect(cornerRadius: AppToken.cardCornerRadius, style: .continuous))
    }

    func actionCardStyle() -> some View {
        padding(.horizontal, AppToken.cardPadding)
            .background(Color(.card), in: .rect(cornerRadius: AppToken.cardCornerRadius, style: .continuous))
    }
}
