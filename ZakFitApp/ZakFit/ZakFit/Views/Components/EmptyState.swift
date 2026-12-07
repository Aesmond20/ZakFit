//
//  EmptyState.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct EmptyState: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: AppToken.stackSpacing) {
            Image(systemName: systemImage)
                .font(AppFont.title)
                .foregroundStyle(Color(.brand))
                .frame(width: AppToken.emptyIconSize, height: AppToken.emptyIconSize)
                .background(Color(.brandSoft), in: .rect(cornerRadius: AppToken.Primitive.radiusXl, style: .continuous))
                .accessibilityHidden(true)
            Text(title)
                .font(AppFont.title)
                .foregroundStyle(Color(.ink))
            Text(message)
                .font(AppFont.subheadline)
                .foregroundStyle(Color(.textSecondary))
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppToken.Primitive.spacing10)
    }
}
