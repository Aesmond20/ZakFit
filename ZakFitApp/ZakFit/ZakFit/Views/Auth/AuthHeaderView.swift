//
//  AuthHeaderView.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct AuthHeaderView: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: AppToken.Primitive.spacing2) {
            Text(title)
                .font(AppFont.largeTitle)
                .foregroundStyle(Color(.ink))
            Text(subtitle)
                .font(AppFont.body)
                .foregroundStyle(Color(.textSecondary))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    AuthHeaderView(title: "Connexion", subtitle: "Content de te revoir !")
        .padding(AppToken.screenPadding)
        .screenBackground()
}
