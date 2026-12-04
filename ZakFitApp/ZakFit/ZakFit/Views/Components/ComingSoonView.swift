//
//  ComingSoonView.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct ComingSoonView: View {
    let title: String
    let systemImage: String
    
    var body: some View {
        ContentUnavailableView(
            title,
            systemImage: systemImage,
            description: Text("Écran en cours de construction")
        )
        .screenBackground()
    }
}
