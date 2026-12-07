//
//  BottomActionButton.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct BottomActionButton: View {
    let title: String
    var isLoading = false
    let action: () async -> Void

    var body: some View {
        Button {
            Task { await action() }
        } label: {
            if isLoading {
                ProgressView().tint(Color(.ink))
            } else {
                Text(title)
            }
        }
        .buttonStyle(.primary)
        .disabled(isLoading)
        .padding(.horizontal, AppToken.screenPadding)
        .padding(.top, AppToken.Primitive.spacing2)
        .background(Color(.surface))
    }
}
