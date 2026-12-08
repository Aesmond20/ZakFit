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
    
    static func apiDayString(_ date: Date) -> String {
        apiDayFormatter.string(from: date)
    }

    static func relativeDay(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Aujourd'hui" }
        if calendar.isDateInYesterday(date) { return "Hier" }
        let text = date.formatted(.dateTime.weekday(.wide).locale(locale))
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    static func time(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).locale(locale))
    }

    static func kcal(_ value: Double) -> String {
        "\(number(Int(value.rounded()))) kcal"
    }

    static func grams(_ value: Double) -> String {
        "\(decimal(value)) g"
    }
    
    static func shortDateTime(_ date: Date) -> String {
        "\(date.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(locale))) à \(time(date))"
    }

    static func minutes(_ value: Int) -> String {
        "\(number(value)) min"
    }
    
    static func dayNumber(_ date: Date) -> String {
        date.formatted(.dateTime.day().locale(locale))
    }

    static func monthYear(_ date: Date) -> String {
        let text = date.formatted(.dateTime.month(.wide).year().locale(locale))
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    static func period(from: Date, to: Date) -> String {
        let calendar = Calendar.current
        let dayMonth = Date.FormatStyle.dateTime.day().month(.wide).locale(locale)
        if calendar.isDate(from, inSameDayAs: to) {
            return to.formatted(dayMonth)
        }
        if calendar.isDate(from, equalTo: to, toGranularity: .month) {
            return "\(dayNumber(from)) – \(to.formatted(dayMonth))"
        }
        if calendar.isDate(from, equalTo: to, toGranularity: .year) {
            return "\(from.formatted(dayMonth)) – \(to.formatted(dayMonth))"
        }
        let full = Date.FormatStyle.dateTime.day().month(.abbreviated).year().locale(locale)
        return "\(from.formatted(full)) – \(to.formatted(full))"
    }

    static func hoursMinutes(_ totalMinutes: Int) -> String {
        guard totalMinutes >= 60 else { return minutes(totalMinutes) }
        let rest = totalMinutes % 60
        return rest == 0 ? "\(totalMinutes / 60) h" : "\(totalMinutes / 60) h \(String(format: "%02d", rest))"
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
