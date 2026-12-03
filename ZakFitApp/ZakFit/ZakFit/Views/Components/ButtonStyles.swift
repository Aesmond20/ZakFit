//
//  ButtonStyles.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.headline)
            .foregroundStyle(Color(.ink))
            .padding(.horizontal, AppToken.buttonHorizontalPadding)
            .frame(maxWidth: .infinity, minHeight: AppToken.buttonHeight)
            .background(
                configuration.isPressed ? Color(.brandPressed) : Color(.brand),
                in: .rect(cornerRadius: AppToken.buttonCornerRadius, style: .continuous)
            )
            .opacity(isEnabled ? 1 : AppToken.disabledOpacity)
            .animation(AppToken.buttonPressedAnimation, value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    var isDestructive = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.headline)
            .foregroundStyle(isDestructive ? Color(.danger) : Color(.ink))
            .padding(.horizontal, AppToken.buttonHorizontalPadding)
            .frame(maxWidth: .infinity, minHeight: AppToken.buttonHeight)
            .background(Color(.card), in: .rect(cornerRadius: AppToken.buttonCornerRadius, style: .continuous))
            .opacity(configuration.isPressed ? AppToken.disabledOpacity : (isEnabled ? 1 : AppToken.disabledOpacity))
            .animation(AppToken.buttonPressedAnimation, value: configuration.isPressed)
    }
}

struct LinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.subheadline)
            .foregroundStyle(Color(.ink))
            .frame(minHeight: AppToken.minimumTapSize)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? AppToken.disabledOpacity : 1)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: Self { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: Self { SecondaryButtonStyle() }
    static var destructive: Self { SecondaryButtonStyle(isDestructive: true) }
}

extension ButtonStyle where Self == LinkButtonStyle {
    static var link: Self { LinkButtonStyle() }
}
