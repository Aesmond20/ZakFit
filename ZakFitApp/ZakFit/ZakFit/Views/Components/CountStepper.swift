//
//  CountStepper.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//


import SwiftUI

struct CountStepper: View {
    let accessibilityLabel: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        HStack(spacing: 0) {
            button("minus", isEnabled: value > range.lowerBound) { value -= 1 }
            Text("\(value)")
                .font(AppFont.number)
                .foregroundStyle(Color(.ink))
                .monospacedDigit()
                .frame(minWidth: AppToken.Primitive.spacing6)
            button("plus", isEnabled: value < range.upperBound) { value += 1 }
        }
        .accessibilityRepresentation {
            Stepper(accessibilityLabel, value: $value, in: range)
        }
    }

    private func button(_ systemImage: String, isEnabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(AppFont.headline)
                .foregroundStyle(Color(.ink))
                .frame(width: AppToken.stepperButtonSize, height: AppToken.stepperButtonSize)
                .background(Color(.brandSoft), in: .circle)
                .frame(width: AppToken.minimumTapSize, height: AppToken.minimumTapSize)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : AppToken.disabledOpacity)
    }
}
