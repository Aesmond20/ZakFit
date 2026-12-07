//
//  DisplayValue.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct DisplayValue: View {
    let value: String
    let unit: String

    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = AppToken.displaySize

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: AppToken.Primitive.spacing2) {
            Text(value)
                .font(.system(size: displaySize, weight: .black).width(.expanded))
                .foregroundStyle(Color(.ink))
            Text(unit)
                .font(AppFont.title)
                .foregroundStyle(Color(.textSecondary))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .accessibilityElement(children: .combine)
    }
}
