//
//  SheetHeader.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct SheetHeader: View {
    let title: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack {
            Text(title)
                .font(AppFont.title)
                .foregroundStyle(Color(.ink))
            Spacer()
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(AppFont.subheadline)
                    .foregroundStyle(Color(.ink))
                    .frame(width: AppToken.roundButtonSize, height: AppToken.roundButtonSize)
                    .background(Color(.card), in: .circle)
                    .frame(width: AppToken.minimumTapSize, height: AppToken.minimumTapSize)
            }
            .accessibilityLabel("Fermer")
        }
    }
}
