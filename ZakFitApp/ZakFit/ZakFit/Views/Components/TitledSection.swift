//
//  TitledSection.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct TitledSection<Content: View>: View {
    let title: String
    var trailing: String? = nil
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: AppToken.stackSpacing) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(AppFont.headline)
                    .foregroundStyle(Color(.ink))
                Spacer()
                if let trailing {
                    Text(trailing)
                        .font(AppFont.subheadline)
                        .foregroundStyle(Color(.textSecondary))
                }
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
