//
//  CalorieRingCard.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct CalorieRingCard: View {
    let value: String
    let caption: String
    let progress: Double
    let isOver: Bool
    let consumed: Int
    let target: Int?
    let burned: Int

    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = AppToken.displaySize

    var body: some View {
        VStack(spacing: AppToken.sectionSpacing) {
            ZStack {
                Circle()
                    .stroke(Color(.textSecondary), lineWidth: AppToken.ringLineWidth)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        isOver ? Color(.danger) : Color(.brand),
                        style: StrokeStyle(lineWidth: AppToken.ringLineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 0) {
                    Text(value)
                        .font(.system(size: displaySize, weight: .black).width(.expanded))
                        .foregroundStyle(Color(.card))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Text(caption)
                        .font(AppFont.subheadline)
                        .foregroundStyle(Color(.textTertiary))
                }
                .padding(.horizontal, AppToken.ringLineWidth)
            }
            .frame(width: AppToken.ringSize, height: AppToken.ringSize)
            .animation(.snappy, value: progress)

            HStack(spacing: AppToken.sectionSpacing) {
                stat(Formatters.number(consumed), label: "mangées")
                stat(targetText, label: "objectif")
                stat(Formatters.number(burned), label: "dépensées")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(AppToken.sectionSpacing)
        .background(Color(.ink), in: .rect(cornerRadius: AppToken.cardCornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var targetText: String {
        guard let target else {
            return "—"
        }
        return Formatters.number(target)
    }

    private func stat(_ number: String, label: String) -> some View {
        VStack(spacing: AppToken.Primitive.spacing05) {
            Text(number)
                .font(AppFont.headline)
                .foregroundStyle(Color(.card))
            Text(label)
                .font(AppFont.footnote)
                .foregroundStyle(Color(.textTertiary))
        }
    }
}

#Preview {
    CalorieRingCard(value: "660", caption: "kcal restantes", progress: 0.69,
                    isOver: false, consumed: 1480, target: 2140, burned: 312)
        .padding(AppToken.screenPadding)
        .screenBackground()
}
