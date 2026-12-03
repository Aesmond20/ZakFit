//
//  MessageBanner.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import SwiftUI

struct MessageBanner: View {
    enum Kind {
        case motivation, alert, success, error

        var systemImage: String {
            switch self {
            case .motivation: "flame"
            case .alert: "bell"
            case .success: "checkmark"
            case .error: "exclamationmark.circle"
            }
        }

        var tint: Color {
            switch self {
            case .motivation: Color(.brand)
            case .alert: Color(.warning)
            case .success: Color(.success)
            case .error: Color(.danger)
            }
        }
    }

    let kind: Kind
    let text: String

    var body: some View {
        HStack(spacing: AppToken.stackSpacing) {
            Image(systemName: kind.systemImage)
                .font(AppFont.footnote.weight(.semibold))
                .foregroundStyle(kind.tint)
                .frame(width: AppToken.messageIconSize, height: AppToken.messageIconSize)
                .background(Color(.brandSoft), in: .circle)
                .accessibilityHidden(true)
            Text(text)
                .font(AppFont.subheadline)
                .foregroundStyle(Color(.ink))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .cardStyle()
    }
}
