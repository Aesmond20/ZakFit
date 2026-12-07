//
//  Legend.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct LegendDot: View {
    let color: Color

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: AppToken.legendDotSize, height: AppToken.legendDotSize)
            .accessibilityHidden(true)
    }
}
