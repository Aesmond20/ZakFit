//
//  AppFont.swift
//  ZakFit
//
//  Created by Aesmond on 02/12/2026.
//

import SwiftUI

enum AppFont {
    static let largeTitle = Font.system(.largeTitle, weight: .heavy).width(.expanded)   
    static let title = Font.system(.title2, weight: .bold).width(.expanded)
    static let number = Font.system(.title3, weight: .bold).width(.expanded)
    static let headline = Font.headline
    static let body = Font.body
    static let subheadline = Font.system(.subheadline, weight: .medium)
    static let footnote = Font.footnote
    static let caption = Font.system(.caption, weight: .semibold).width(.expanded)
}
