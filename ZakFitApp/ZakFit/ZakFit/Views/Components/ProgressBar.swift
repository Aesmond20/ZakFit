//
//  ProgressBar.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct ProgressBar: View {
    enum Status { case inProgress, reached, exceeded }
    
    let progress: Double
    var status: Status = .inProgress
    
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: AppToken.Primitive.radiusFull)
                    .fill(Color(.brandSoft))
                RoundedRectangle(cornerRadius: AppToken.Primitive.radiusFull)
                    .fill(color)
                    .frame(width: proxy.size.width * min(max(progress, 0), 1))
            }
        }
        .frame(height: AppToken.progressHeight)
        .accessibilityValue("\(Int(min(progress, 1) * 100)) %")
    }
    
    private var color: Color {
        switch status {
        case .inProgress:
            Color(.brand)
        case .reached:
            Color(.success)
        case .exceeded:
            Color(.danger)
        }
    }
}
