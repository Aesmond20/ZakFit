//
//  StatsRow.swift
//  ZakFit
//
//  Created by Aesmond on 08/12/2026.
//

import SwiftUI

struct StatsRow: View {
    struct Item: Identifiable {
        let value: String
        let label: String
        var id: String { label }
    }

    let items: [Item]

    var body: some View {
        HStack(alignment: .top) {
            ForEach(items) { item in
                if item.id != items.first?.id {
                    Spacer(minLength: AppToken.Primitive.spacing2)
                }
                VStack(alignment: .leading, spacing: AppToken.Primitive.spacing05) {
                    Text(item.value)
                        .font(AppFont.number)
                        .foregroundStyle(Color(.ink))
                    Text(item.label)
                        .font(AppFont.footnote)
                        .foregroundStyle(Color(.textSecondary))
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
