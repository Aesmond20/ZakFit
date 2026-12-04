//
//  SegmentedPicker.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//


import SwiftUI

struct SegmentedPicker<Value: Hashable>: View {
    let options: [Value]
    @Binding var selection: Value?
    let label: (Value) -> String

    var body: some View {
        HStack(spacing: AppToken.Primitive.spacing1) {
            ForEach(options, id: \.self) { option in
                let isSelected = selection == option
                Button {
                    selection = option
                } label: {
                    Text(label(option))
                        .font(AppFont.subheadline)
                        .foregroundStyle(isSelected ? Color(.card) : Color(.ink))
                        .frame(maxWidth: .infinity, minHeight: AppToken.minimumTapSize)
                        .background(
                            isSelected ? Color(.ink) : .clear,
                            in: .rect(cornerRadius: AppToken.Primitive.radiusMd, style: .continuous)
                        )
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(AppToken.Primitive.spacing1)
        .background(Color(.card), in: .rect(cornerRadius: AppToken.fieldCornerRadius, style: .continuous))
    }
}
