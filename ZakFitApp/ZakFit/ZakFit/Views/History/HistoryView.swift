//
//  HistoryView.swift
//  ZakFit
//
//  Created by Aesmond on 08/12/2026.
//

import Charts
import SwiftUI

struct HistoryView: View {
    @State private var viewModel = HistoryViewModel()
    @State private var isSearching = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                    Text("Historique")
                        .font(AppFont.largeTitle)
                        .foregroundStyle(Color(.ink))

                    SegmentedPicker(options: HistoryMode.allCases, selection: modeBinding) { $0.label }

                    periodHeader

                    if let message = viewModel.errorMessage {
                        MessageBanner(kind: .error, text: message)
                    }

                    if viewModel.isLoading {
                        ProgressView()
                            .tint(Color(.brand))
                            .frame(maxWidth: .infinity)
                    } else if viewModel.mode == .month {
                        monthCalendar
                        summaryCard
                        searchRow
                    } else {
                        summaryCard
                        searchRow
                        dayList
                    }
                }
                .padding(AppToken.screenPadding)
            }
            .screenBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .refreshable { await viewModel.load() }
            .onAppear { Task { await viewModel.load() } }
            .sheet(isPresented: $isSearching) {
                HistorySearchView(period: viewModel.period) { from, to in
                    Task { await viewModel.showPeriod(from: from, to: to) }
                }
            }
        }
    }

    private var modeBinding: Binding<HistoryMode?> {
        Binding(
            get: { viewModel.mode },
            set: { mode in Task { await viewModel.select(mode) } }
        )
    }

    // MARK: - Période
    @ViewBuilder
    private var periodHeader: some View {
        if viewModel.mode == nil {
            VStack(spacing: AppToken.Primitive.spacing05) {
                Text(viewModel.title)
                    .font(AppFont.headline)
                    .foregroundStyle(Color(.ink))
                if let subtitle = viewModel.subtitle {
                    Text(subtitle)
                        .font(AppFont.footnote)
                        .foregroundStyle(Color(.textSecondary))
                }
            }
            .frame(maxWidth: .infinity, minHeight: AppToken.minimumTapSize)
        } else {
            DaySwitcher(title: viewModel.title, subtitle: viewModel.subtitle,
                        canGoForward: viewModel.canGoForward,
                        previousLabel: viewModel.previousLabel, nextLabel: viewModel.nextLabel) {
                Task { await viewModel.showPrevious() }
            } onNext: {
                Task { await viewModel.showNext() }
            }
        }
    }

    // MARK: - Résumé (non cliquable)
    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: AppToken.cardPadding) {
            StatsRow(items: viewModel.stats)
            if viewModel.mode == .week {
                weekChart
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var weekChart: some View {
        Chart {
            ForEach(viewModel.bars) { bar in
                BarMark(
                    x: .value("Jour", bar.id),
                    y: .value("kcal", bar.kcal),
                    width: .fixed(AppToken.chartBarWidth)
                )
                .foregroundStyle(bar.style == .over ? Color(.danger) : Color(.ink))
                .cornerRadius(AppToken.Primitive.radiusSm)
            }
            if let target = viewModel.targetKcal {
                RuleMark(y: .value("Objectif", target))
                    .foregroundStyle(Color(.textTertiary))
                    .lineStyle(StrokeStyle(
                        lineWidth: AppToken.borderWidth,
                        dash: [AppToken.Primitive.spacing1, AppToken.Primitive.spacing1]
                    ))
            }
        }
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel {
                    if let id = value.as(String.self), let bar = viewModel.bars.first(where: { $0.id == id }) {
                        Text(bar.letter)
                            .font(AppFont.footnote)
                            .foregroundStyle(bar.style == .upcoming ? Color(.textTertiary) : Color(.textSecondary))
                    }
                }
            }
        }
        .frame(height: AppToken.chartHeight)
    }

    // MARK: - Recherche
    private var searchRow: some View {
        Button {
            isSearching = true
        } label: {
            ListRow(systemImage: "calendar", title: "Chercher une date", subtitle: "Ex. du 1er au 7 novembre")
        }
        .buttonStyle(.plain)
        .cardStyle()
    }

    // MARK: - Jour par jour
    private var dayList: some View {
        TitledSection(title: "Jour par jour") {
            VStack(spacing: 0) {
                ForEach(viewModel.dayRows) { row in
                    NavigationLink {
                        HistoryDayView(day: row.date)
                    } label: {
                        ListRow(title: row.title, subtitle: row.subtitle,
                                value: row.value, subtitleColor: row.isOver ? Color(.danger) : Color(.textSecondary))
                    }
                    if row.id != viewModel.dayRows.last?.id {
                        Divider().overlay(Color(.divider))
                    }
                }
            }
            .buttonStyle(.plain)
            .cardStyle()
        }
    }

    // MARK: - Calendrier du mois
    private var monthCalendar: some View {
        VStack(alignment: .leading, spacing: AppToken.cardPadding) {
            LazyVGrid(columns: columns, spacing: 0) {
                ForEach(HistoryViewModel.weekdayLetters.indices, id: \.self) { index in
                    Text(HistoryViewModel.weekdayLetters[index])
                        .font(AppFont.footnote)
                        .foregroundStyle(Color(.textSecondary))
                        .accessibilityHidden(true)
                }
            }

            LazyVGrid(columns: columns, spacing: AppToken.Primitive.spacing2) {
                ForEach(0..<viewModel.leadingBlanks, id: \.self) { _ in
                    Color.clear
                }
                ForEach(viewModel.calendarDays) { day in
                    dayCell(day)
                }
            }

            calendarLegend
        }
        .cardStyle()
    }

    @ViewBuilder
    private func dayCell(_ day: HistoryViewModel.CalendarDay) -> some View {
        let cell = VStack(spacing: AppToken.Primitive.spacing1) {
            Text(day.number)
                .font(AppFont.body)
                .foregroundStyle(day.isFuture ? Color(.textTertiary) : Color(.ink))
                .frame(width: AppToken.calendarDaySize, height: AppToken.calendarDaySize)
                .background(day.isToday ? Color(.brand) : .clear, in: .circle)
            Circle()
                .fill(dotColor(day.status))
                .frame(width: AppToken.legendDotSize, height: AppToken.legendDotSize)
        }
        .frame(maxWidth: .infinity, minHeight: AppToken.minimumTapSize)
        .contentShape(.rect)

        if day.isFuture {
            cell
                .accessibilityLabel(Formatters.longDay(day.date))
        } else {
            NavigationLink {
                HistoryDayView(day: day.date)
            } label: {
                cell
            }
            .buttonStyle(.plain)
            .accessibilityLabel(viewModel.accessibilityLabel(for: day))
        }
    }

    private func dotColor(_ status: HistoryViewModel.CalendarDay.Status) -> Color {
        switch status {
        case .inTarget: Color(.success)
        case .over: Color(.danger)
        case .logged: Color(.ink)
        case .none: .clear
        }
    }

    private var calendarLegend: some View {
        HStack(spacing: AppToken.cardPadding) {
            if viewModel.targetKcal != nil {
                legendItem(Color(.success), label: "Objectif respecté")
                legendItem(Color(.danger), label: "Objectif dépassé")
            } else {
                legendItem(Color(.ink), label: "Repas notés")
            }
        }
        .font(AppFont.footnote)
        .foregroundStyle(Color(.textSecondary))
    }

    private func legendItem(_ color: Color, label: String) -> some View {
        HStack(spacing: AppToken.Primitive.spacing2) {
            LegendDot(color: color)
            Text(label)
        }
    }
}

#Preview {
    HistoryView()
}
