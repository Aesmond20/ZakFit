//
//  ComponentsGallery.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

//
//  ComponentsGallery.swift
//  ZakFit
//

import SwiftUI

/// Aperçu de tous les composants
struct ComponentsGallery: View {
    @State private var email = ""
    @State private var password = "court"
    @State private var selected = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                Button("Ajouter un repas", systemImage: "plus") {}
                    .buttonStyle(.primary)
                Button("Libellé") {}.buttonStyle(.secondary)
                Button("Supprimer") {}.buttonStyle(.destructive)
                Button("Pas encore de compte ? Inscris-toi") {}.buttonStyle(.link)

                FormField(label: "Email", placeholder: "prenom@email.fr", text: $email,
                          contentType: .emailAddress, keyboard: .emailAddress)
                FormField(label: "Mot de passe", placeholder: "8 caractères minimum", text: $password,
                          error: "Au moins 8 caractères.", isSecure: true, contentType: .password)

                ListRow(systemImage: "fork.knife", title: "Petit-déjeuner",
                        subtitle: "Avoine, banane, lait", value: "412 kcal", style: .card)
                    .cardStyle()

                VStack(spacing: 0) {
                    ListRow(title: "Titre", subtitle: "Sous-titre", value: "Valeur")
                    Divider().overlay(Color(.divider))
                    ListRow(systemImage: "figure.run", title: "Titre", subtitle: "Sous-titre", value: "Valeur")
                }
                .cardStyle()

                HStack {
                    Chip(title: "Course", isSelected: !selected) { selected.toggle() }
                    Chip(title: "Course", isSelected: selected) { selected.toggle() }
                    RoundAddButton(accessibilityLabel: "Ajouter") {}
                }

                MessageBanner(kind: .motivation, text: "Bravo, objectif atteint !")
                MessageBanner(kind: .alert, text: "N'oublie pas ta séance.")
                MessageBanner(kind: .success, text: "Repas enregistré.")
                MessageBanner(kind: .error, text: "Email ou mot de passe incorrect.")
            }
            .padding(AppToken.screenPadding)
        }
        .screenBackground()
    }
}

#Preview {
    ComponentsGallery()
}
