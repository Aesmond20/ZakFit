//
//  ComponentsGallery.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import SwiftUI

/// Aperçu de tous les composants de `Views/Components/`, à comparer avec la bibliothèque v2 de la maquette.
struct ComponentsGallery: View {
    @State private var email = ""
    @State private var password = "court"
    @State private var selected = true
    @State private var sex: Sex? = .female
    @State private var count = 4

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                group("Boutons") {
                    Button("Ajouter un repas", systemImage: "plus") {}
                        .buttonStyle(PrimaryButtonStyle())
                    Button("Libellé") {}.buttonStyle(SecondaryButtonStyle())
                    Button("Supprimer") {}.buttonStyle(SecondaryButtonStyle(isDestructive: true))
                    Button("Pas encore de compte ? Inscris-toi") {}.buttonStyle(LinkButtonStyle())
                }

                group("Champs") {
                    FormField(label: "Email", placeholder: "prenom@email.fr", text: $email,
                              contentType: .emailAddress, keyboard: .emailAddress)
                    FormField(label: "Mot de passe", placeholder: "8 caractères minimum", text: $password,
                              hint: "8 caractères minimum.", isSecure: true, contentType: .password)
                    FormField(label: "Mot de passe", placeholder: "8 caractères minimum", text: $password,
                              error: "Au moins 8 caractères.", isSecure: true, contentType: .password)
                }

                group("Carte et lignes") {
                    ListRow(systemImage: "fork.knife", title: "Petit-déjeuner",
                            subtitle: "Avoine, banane, lait", value: "412 kcal", style: .card)
                        .cardStyle()

                    VStack(spacing: 0) {
                        ListRow(title: "Titre", subtitle: "Sous-titre", value: "Valeur")
                        Divider().overlay(Color(.divider))
                        ListRow(systemImage: "figure.run", title: "Titre", subtitle: "Sous-titre", value: "Valeur")
                        Divider().overlay(Color(.divider))
                        ListRow(title: "Samedi 21 novembre", subtitle: "2 activités",
                                subtitleAlert: "+70 kcal sur l'objectif", value: "2 210 kcal")
                    }
                    .listCardStyle()

                    VStack(alignment: .leading, spacing: 0) {
                        Text("Carte avec une action en bas")
                            .font(AppFont.body)
                            .padding(.vertical, AppToken.cardPadding)
                        Divider().overlay(Color(.divider))
                        CardActionRow(title: "Modifier mon objectif calorique", systemImage: "pencil")
                    }
                    .actionCardStyle()
                }

                group("Actions rapides") {
                    HStack(spacing: AppToken.cardPadding) {
                        QuickActionCard(title: "Ajouter\nun repas", systemImage: "fork.knife") {}
                        QuickActionCard(title: "Ajouter\nune activité", systemImage: "figure.run") {}
                    }
                }

                group("Puces et bouton +") {
                    HStack {
                        Chip(title: "Course", isSelected: !selected) { selected.toggle() }
                        Chip(title: "Course", isSelected: selected) { selected.toggle() }
                        RoundAddButton(accessibilityLabel: "Ajouter") {}
                    }
                }
                
                group("Puces sur plusieurs lignes, contrôle segmenté, section") {
                    FlowLayout {
                        ForEach(HealthGoal.allCases) { goal in
                            Chip(title: goal.label, isSelected: goal == .gainMuscle) {}
                        }
                    }
                    SegmentedPicker(options: Sex.allCases, selection: $sex) { $0.label }
                    TitledSection(title: "Titre de section", trailing: "7 derniers jours") {
                        ListRow(title: "Ligne", value: "Valeur").listCardStyle()
                    }
                }
                
                group("Feuille, jour, légende") {
                    SheetHeader(title: "Nouveau repas")
                    DaySwitcher(title: "Aujourd'hui", subtitle: "Lundi 23 novembre", canGoForward: false) {} onNext: {}
                    HStack(spacing: AppToken.cardPadding) {
                        ForEach(Macro.allCases) { macro in
                            HStack(spacing: AppToken.Primitive.spacing2) {
                                LegendDot(color: macro.color)
                                Text(macro.label).font(AppFont.footnote)
                            }
                        }
                    }
                    BottomActionButton(title: "Ajouter un repas", systemImage: "plus") {}
                }

                group("Jauges") {
                    ProgressBar(progress: 0.7)
                    ProgressBar(progress: 1, status: .reached)
                    ProgressBar(progress: 1, status: .exceeded)
                }
                
                group("Chiffres clés") {
                    StatsRow(items: [
                        .init(value: "1 993", label: "kcal / jour en moy."),
                        .init(value: "3", label: "séances"),
                        .init(value: "130 min", label: "d'activité")
                    ])
                    .cardStyle()
                }
                
                group("Grand chiffre, compteur, bouton du bas") {
                    DisplayValue(value: "2 140", unit: "kcal / jour")
                    CountStepper(accessibilityLabel: "Séances par semaine", value: $count, range: 0...14)
                    BottomActionButton(title: "Enregistrer") {}
                }

                group("Bandeaux de message") {
                    MessageBanner(kind: .motivation, text: "Bravo, objectif atteint !")
                    MessageBanner(kind: .alert, text: "N'oublie pas ta séance.")
                    MessageBanner(kind: .success, text: "Repas enregistré.")
                    MessageBanner(kind: .error, text: "Email ou mot de passe incorrect.")
                }
                
                EmptyState(systemImage: "figure.run", title: "Aucune activité trouvée", message: "Essaie une autre période.")
            }
            .padding(AppToken.screenPadding)
        }
        .screenBackground()
    }

    /// Titre d'un groupe de composants + les composants.
    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AppToken.stackSpacing) {
            Text(title)
                .font(AppFont.caption)
                .foregroundStyle(Color(.textSecondary))
            content()
        }
    }
}

#Preview {
    ComponentsGallery()
}
