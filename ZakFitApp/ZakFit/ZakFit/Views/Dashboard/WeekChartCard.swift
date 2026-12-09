//
//  WeekChartCard.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import Charts
import SwiftUI

struct WeekChartCard: View {
    let bars: [DashboardViewModel.DayBar]
    let averageKcal: Int
    let targetKcal: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: AppToken.cardPadding) {
            ListRow(title: "Calories mangées", subtitle: "Moyenne \(Formatters.number(averageKcal)) kcal / jour",
                    verticalPadding: 0)

            Chart {
                ForEach(bars) { bar in
                    BarMark(
                        x: .value("Jour", bar.id),
                        y: .value("kcal", bar.kcal),
                        width: .fixed(AppToken.chartBarWidth)
                    )
                    .foregroundStyle(color(for: bar.style))
                    .cornerRadius(AppToken.Primitive.radiusSm)
                }
                if let targetKcal {
                    RuleMark(y: .value("Objectif", targetKcal))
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
                        if let id = value.as(String.self), let bar = bars.first(where: { $0.id == id }) {
                            Text(bar.letter)
                                .font(AppFont.footnote)
                                .foregroundStyle(bar.style == .today ? Color(.ink) : Color(.textSecondary))
                        }
                    }
                }
            }
            .frame(height: AppToken.chartHeight)

            legend
        }
        .cardStyle()
    }

    private var legend: some View {
        HStack(spacing: AppToken.cardPadding) {
            legendDot(Color(.ink), label: "Dans l'objectif")
            legendDot(Color(.danger), label: "Dépassé")
            if targetKcal != nil {
                HStack(spacing: AppToken.Primitive.spacing2) {
                    Rectangle()
                        .fill(Color(.textTertiary))
                        .frame(width: AppToken.Primitive.spacing3, height: AppToken.Primitive.spacing05)
                    Text("Objectif")
                }
            }
        }
        .font(AppFont.footnote)
        .foregroundStyle(Color(.textSecondary))
    }

    private func legendDot(_ color: Color, label: String) -> some View {
        HStack(spacing: AppToken.Primitive.spacing2) {
            Circle()
                .fill(color)
                .frame(width: AppToken.legendDotSize, height: AppToken.legendDotSize)
            Text(label)
        }
    }

    private func color(for style: DashboardViewModel.DayBar.Style) -> Color {
        switch style {
        case .inTarget: Color(.ink)
        case .over: Color(.danger)
        case .today: Color(.brand)
        }
    }
}

#Preview {
    WeekChartCard(
        bars: [
            DashboardViewModel.DayBar(id: "2026-11-17", letter: "M", kcal: 1850, style: .inTarget),
            DashboardViewModel.DayBar(id: "2026-11-18", letter: "M", kcal: 2050, style: .inTarget),
            DashboardViewModel.DayBar(id: "2026-11-19", letter: "J", kcal: 1900, style: .inTarget),
            DashboardViewModel.DayBar(id: "2026-11-20", letter: "V", kcal: 2120, style: .inTarget),
            DashboardViewModel.DayBar(id: "2026-11-21", letter: "S", kcal: 2280, style: .over),
            DashboardViewModel.DayBar(id: "2026-11-22", letter: "D", kcal: 2010, style: .inTarget),
            DashboardViewModel.DayBar(id: "2026-11-23", letter: "L", kcal: 1480, style: .today)
        ],
        averageKcal: 1955,
        targetKcal: 2140
    )
    .padding(AppToken.screenPadding)
    .screenBackground()
}
