//
//  Formatters.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

/// Mise en forme des nombres et des dates en français.
enum Formatters {
    static let locale = Locale(identifier: "fr_FR")

    static func number(_ value: Int) -> String {
        value.formatted(.number.locale(locale))
    }

    static func decimal(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)).locale(locale))
    }

    static func longDay(_ date: Date) -> String {
        let text = date.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(locale))
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    static func weekdayLetter(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.narrow).locale(locale)).uppercased()
    }

    static func apiDay(_ text: String) -> Date? {
        apiDayFormatter.date(from: text)
    }

    private static let apiDayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "Europe/Paris")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
