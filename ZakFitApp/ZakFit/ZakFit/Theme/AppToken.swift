//
//  AppToken.swift
//  ZakFit
//
//  Created by Aesmond on 02/12/2026.
//

import SwiftUI

enum AppToken {
    static let screenPadding = Primitive.spacing5
    static let sectionSpacing = Primitive.spacing6
    static let stackSpacing = Primitive.spacing3

    static let cardPadding = Primitive.spacing4
    static let cardContentSpacing = Primitive.spacing3
    static let cardCornerRadius = Primitive.radiusLg
    static let listCardVerticalPadding = Primitive.spacing1
    static let listRowVerticalPadding = Primitive.spacing3
    static let messageSpacing = Primitive.spacing2

    static let buttonHeight: CGFloat = 52
    static let buttonHorizontalPadding = Primitive.spacing5
    static let buttonIconSpacing = Primitive.spacing2
    static let buttonCornerRadius = Primitive.radiusLg
    static let buttonPressedAnimation = Animation.snappy
    static let disabledOpacity = 0.4

    static let fieldHeight: CGFloat = 52
    static let fieldHorizontalPadding = Primitive.spacing4
    static let fieldLabelSpacing = Primitive.spacing2
    static let fieldCornerRadius = Primitive.radiusLg
    static let borderWidth: CGFloat = 1

    static let chipHeight: CGFloat = 36
    static let chipHorizontalPadding = Primitive.spacing4
    static let chipCornerRadius = Primitive.radiusFull
    static let progressHeight = Primitive.spacing2

    static let iconSize: CGFloat = 24
    static let iconTileSize: CGFloat = 40
    static let cardIconTileSize: CGFloat = 44
    static let iconTileCornerRadius = Primitive.radiusMd
    static let messageIconSize: CGFloat = 32
    static let minimumTapSize: CGFloat = 44
    static let roundButtonSize: CGFloat = 36
    static let stepperButtonSize: CGFloat = 40
    static let quantityButtonSize = Primitive.spacing12
    static let emptyIconSize = Primitive.spacing16
    static let displaySize: CGFloat = 44

    static let ringSize: CGFloat = 156
    static let ringLineWidth = Primitive.spacing3
    static let quickActionHeight: CGFloat = 132
    static let chartHeight: CGFloat = 92
    static let chartBarWidth = Primitive.spacing6
    static let legendDotSize = Primitive.spacing2
    static let calendarDaySize = Primitive.spacing8

    enum Primitive {
        static let spacing0: CGFloat = 0
        static let spacing05: CGFloat = 2
        static let spacing1: CGFloat = 4
        static let spacing2: CGFloat = 8
        static let spacing3: CGFloat = 12
        static let spacing4: CGFloat = 16
        static let spacing5: CGFloat = 20
        static let spacing6: CGFloat = 24
        static let spacing8: CGFloat = 32
        static let spacing10: CGFloat = 40
        static let spacing12: CGFloat = 48
        static let spacing16: CGFloat = 64

        static let radiusXs: CGFloat = 4
        static let radiusSm: CGFloat = 8
        static let radiusMd: CGFloat = 12
        static let radiusLg: CGFloat = 16
        static let radiusXl: CGFloat = 20
        static let radiusXxl: CGFloat = 24
        static let radiusFull: CGFloat = 99
    }
}
