//
//  HistoryViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 08/12/2026.
//

import SwiftUI

@Observable
final class HistoryViewModel {
    struct Period: Equatable {
        let from: Date
        let to: Date
    }

    struct DayBar: Identifiable {
        enum Style { case inTarget, over, upcoming }

        let id: String
        let letter: String
        let kcal: Int
        let style: Style
    }

    struct DayRow: Identifiable {
        let id: String
        let date: Date
        let title: String
        let subtitle: String
        let overText: String?       // « +70 kcal sur l'objectif », affiché en rouge
        let value: String
    }

    struct CalendarDay: Identifiable {
        enum Status { case inTarget, over, logged, none }

        let id: String
        let date: Date
        let number: String
        let status: Status
        let isToday: Bool
        let isFuture: Bool
    }

    static let weekdayLetters = ["L", "M", "M", "J", "V", "S", "D"]

    private(set) var mode: HistoryMode? = .week    
    private(set) var anchor = Calendar.current.startOfDay(for: .now)
    private(set) var customPeriod: Period?
    private(set) var history: History?
    private(set) var targetKcal: Int?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private var hasLoaded = false

    private let summaryService = SummaryService()
    private let goalService = GoalService()

    private let calendar: Calendar = {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }()

    private var today: Date { calendar.startOfDay(for: .now) }

    // MARK: - Chargement
    func load() async {
        if !hasLoaded { isLoading = true }
        errorMessage = nil
        defer {
            isLoading = false
            hasLoaded = true
        }

        let requested = period
        do {
            async let periodHistory = summaryService.history(from: requested.from, to: requested.to)
            async let goal = goalService.current()
            let result = try await periodHistory
            guard requested == period else { return }
            history = result
            let currentGoal = try await goal
            targetKcal = currentGoal?.dailyCalories
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func select(_ newMode: HistoryMode?) async {
        guard let newMode, newMode != mode else { return }
        mode = newMode
        customPeriod = nil
        anchor = today
        await load()
    }

    func showPrevious() async {
        move(by: -1)
        await load()
    }

    func showNext() async {
        guard canGoForward else { return }
        move(by: 1)
        await load()
    }

    func showPeriod(from: Date, to: Date) async {
        mode = nil
        customPeriod = Period(from: calendar.startOfDay(for: from), to: calendar.startOfDay(for: to))
        await load()
    }

    private func move(by value: Int) {
        let component: Calendar.Component = mode == .month ? .month : .weekOfYear
        anchor = calendar.date(byAdding: component, value: value, to: anchor) ?? anchor
    }

    // MARK: - Période affichée
    var period: Period {
        switch mode {
        case .week: interval(of: .weekOfYear)
        case .month: interval(of: .month)
        case nil: customPeriod ?? Period(from: today, to: today)
        }
    }

    private func interval(of component: Calendar.Component) -> Period {
        guard let interval = calendar.dateInterval(of: component, for: anchor),
              let last = calendar.date(byAdding: .day, value: -1, to: interval.end)
        else {
            return Period(from: anchor, to: anchor)
        }
        return Period(from: interval.start, to: last)
    }

    var canGoForward: Bool { period.to < today }

    var title: String {
        mode == .month ? Formatters.monthYear(period.from) : Formatters.period(from: period.from, to: period.to)
    }

    var subtitle: String? {
        switch mode {
        case .week:
            return weekSubtitle
        case .month:
            return nil
        case nil:
            let count = (calendar.dateComponents([.day], from: period.from, to: period.to).day ?? 0) + 1
            return "Période choisie · \(count) jour\(count > 1 ? "s" : "")"
        }
    }

    private var weekSubtitle: String {
        let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let days = calendar.dateComponents([.day], from: period.from, to: currentWeekStart).day ?? 0
        switch days / 7 {
        case 0: return "Cette semaine"
        case 1: return "Semaine dernière"
        case let weeks: return "Il y a \(weeks) semaines"
        }
    }

    var previousLabel: String { mode == .month ? "Mois précédent" : "Semaine précédente" }
    var nextLabel: String { mode == .month ? "Mois suivant" : "Semaine suivante" }

    // MARK: - Résumé
    private var averageKcal: Int {
        let days = history?.days.filter { $0.mealCount > 0 } ?? []
        guard !days.isEmpty else { return 0 }
        return days.map(\.kcalConsumed).reduce(0, +) / days.count
    }

    var stats: [StatsRow.Item] {
        let sessions = history?.activity.sessions ?? 0
        let minutes = history?.activity.activeMinutes ?? 0
        return [
            StatsRow.Item(value: Formatters.number(averageKcal), label: "kcal / jour en moy."),
            StatsRow.Item(value: Formatters.number(sessions), label: sessions > 1 ? "séances" : "séance"),
            StatsRow.Item(value: mode == .week ? Formatters.minutes(minutes) : Formatters.hoursMinutes(minutes),
                          label: "d'activité")
        ]
    }

    // MARK: - Graphique de la semaine
    var bars: [DayBar] {
        (history?.days ?? []).compactMap { totals in
            guard let date = Formatters.apiDay(totals.date) else { return nil }
            var style = DayBar.Style.inTarget
            if date > today {
                style = .upcoming
            } else if let targetKcal, totals.kcalConsumed > targetKcal {
                style = .over
            }
            return DayBar(id: totals.date, letter: Formatters.weekdayLetter(date),
                          kcal: totals.kcalConsumed, style: style)
        }
    }

    // MARK: - Jour par jour
    var dayRows: [DayRow] {
        (history?.days ?? []).reversed().compactMap { totals in
            guard let date = Formatters.apiDay(totals.date), date <= today else { return nil }
            var gap = 0
            if let targetKcal {
                gap = totals.kcalConsumed - targetKcal
            }
            let isOver = totals.mealCount > 0 && gap > 0
            return DayRow(
                id: totals.date,
                date: date,
                title: Formatters.longDay(date),
                subtitle: isOver ? sessionsText(totals.activity.sessions) : activityText(totals.activity),
                overText: isOver ? "+\(Formatters.number(gap)) kcal sur l'objectif" : nil,
                value: totals.mealCount > 0 ? Formatters.kcal(Double(totals.kcalConsumed)) : "Aucun repas"
            )
        }
    }

    private func sessionsText(_ sessions: Int) -> String {
        switch sessions {
        case 0: "Aucune activité"
        case 1: "1 activité"
        default: "\(sessions) activités"
        }
    }

    private func activityText(_ activity: ActivityTotals) -> String {
        guard activity.sessions > 0 else { return sessionsText(0) }
        return "\(sessionsText(activity.sessions)) · \(Formatters.minutes(activity.activeMinutes))"
    }

    // MARK: - Calendrier du mois
    var leadingBlanks: Int {
        let weekday = calendar.component(.weekday, from: period.from)
        return (weekday - calendar.firstWeekday + 7) % 7
    }

    var calendarDays: [CalendarDay] {
        (history?.days ?? []).compactMap { totals in
            guard let date = Formatters.apiDay(totals.date) else { return nil }
            let isFuture = date > today
            var status = CalendarDay.Status.logged
            if totals.mealCount == 0 || isFuture {
                status = .none
            } else if let targetKcal {
                status = totals.kcalConsumed > targetKcal ? .over : .inTarget
            }
            return CalendarDay(id: totals.date, date: date, number: Formatters.dayNumber(date),
                               status: status, isToday: calendar.isDateInToday(date), isFuture: isFuture)
        }
    }

    func accessibilityLabel(for day: CalendarDay) -> String {
        var status = ""
        switch day.status {
        case .inTarget: status = "objectif respecté"
        case .over: status = "objectif dépassé"
        case .logged: status = "repas notés"
        case .none: status = "aucun repas"
        }
        return "\(Formatters.longDay(day.date)), \(status)"
    }
}
