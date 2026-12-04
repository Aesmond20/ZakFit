//
//  TitledSection.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct TitledSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: AppToken.stackSpacing) {
            Text(title)
                .font(AppFont.headline)
                .foregroundStyle(Color(.ink))
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
