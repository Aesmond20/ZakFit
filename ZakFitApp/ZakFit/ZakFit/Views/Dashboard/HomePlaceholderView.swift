//
//  HomePlaceholderView.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

/// Écran provisoire après connexion
struct HomePlaceholderView: View {
    @Environment(SessionStore.self) private var session
    let user: User

    var body: some View {
        VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
            AuthHeaderView(title: "Salut \(user.firstName) !", subtitle: user.email)
            Spacer()
            Button("Se déconnecter", systemImage: "rectangle.portrait.and.arrow.right") {
                session.signOut()
            }
            .buttonStyle(.destructive)
        }
        .padding(AppToken.screenPadding)
        .screenBackground()
    }
}

#Preview {
    HomePlaceholderView(
        user: User(
            id: UUID(),
            firstName: "Ambre",
            lastName: "Brisson",
            email: "ambre@email.fr",
            birthDate: nil,
            sex: .female,
            heightCm: 169,
            weightKg: 62,
            healthGoal: .gainMuscle,
            dietaryPreferences: []
        )
    )
    .environment(SessionStore())
}
