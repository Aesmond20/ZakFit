//
//  EditProfileView.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct EditProfileView: View {
    @Environment(SessionStore.self) private var session
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ProfileFormViewModel

    init(user: User) {
        _viewModel = State(initialValue: ProfileFormViewModel(user: user, mode: .edit))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                header

                if let message = viewModel.errorMessage {
                    MessageBanner(kind: .error, text: message)
                }

                VStack(spacing: AppToken.stackSpacing) {
                    HStack(alignment: .top, spacing: AppToken.stackSpacing) {
                        FormField(label: "Prénom", placeholder: "Prénom", text: $viewModel.firstName,
                                  error: viewModel.firstNameError, contentType: .givenName)
                        FormField(label: "Nom", placeholder: "Nom", text: $viewModel.lastName,
                                  error: viewModel.lastNameError, contentType: .familyName)
                    }
                    FormField(label: "Email", placeholder: "prenom@email.fr", text: $viewModel.email,
                              error: viewModel.emailError, contentType: .emailAddress, keyboard: .emailAddress)
                    HStack(alignment: .top, spacing: AppToken.stackSpacing) {
                        FormField(label: "Taille (cm)", placeholder: "169", text: $viewModel.heightText,
                                  error: viewModel.heightError, keyboard: .numberPad)
                        FormField(label: "Poids (kg)", placeholder: "62", text: $viewModel.weightText,
                                  error: viewModel.weightError, keyboard: .decimalPad)
                    }
                }

                TitledSection(title: "Objectif santé") {
                    FlowLayout {
                        ForEach(HealthGoal.allCases) { goal in
                            Chip(title: goal.label, isSelected: viewModel.healthGoal == goal) {
                                viewModel.healthGoal = goal
                            }
                        }
                    }
                }

                TitledSection(title: "Préférences alimentaires") {
                    FlowLayout {
                        Chip(title: "Aucune", isSelected: viewModel.preferences.isEmpty) {
                            viewModel.preferences.removeAll()
                        }
                        ForEach(DietaryPreference.allCases) { preference in
                            Chip(title: preference.label, isSelected: viewModel.preferences.contains(preference)) {
                                viewModel.toggle(preference)
                            }
                        }
                    }
                }

                TitledSection(title: "Changer de mot de passe") {
                    VStack(spacing: AppToken.stackSpacing) {
                        FormField(label: "Nouveau mot de passe", placeholder: "8 caractères minimum",
                                  text: $viewModel.password, error: viewModel.passwordError,
                                  isSecure: true, contentType: .newPassword)
                        FormField(label: "Confirmation", placeholder: "Retape le mot de passe",
                                  text: $viewModel.confirmPassword, error: viewModel.confirmPasswordError,
                                  isSecure: true, contentType: .newPassword)
                    }
                }
            }
            .padding(AppToken.screenPadding)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) { saveButton }
        .screenBackground()
        .presentationDragIndicator(.visible)
    }

    private var header: some View {
        HStack {
            Text("Modifier le profil")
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

    private var saveButton: some View {
        Button {
            Task {
                if let user = await viewModel.save() {
                    session.update(user)
                    dismiss()
                }
            }
        } label: {
            if viewModel.isSaving {
                ProgressView().tint(Color(.ink))
            } else {
                Text("Enregistrer")
            }
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(viewModel.isSaving)
        .padding(.horizontal, AppToken.screenPadding)
        .padding(.top, AppToken.Primitive.spacing2)
        .background(Color(.surface))
    }
}

#Preview {
    EditProfileView(
        user: User(id: UUID(), firstName: "Ambre", lastName: "Brisson", email: "ambre@email.fr",
                   birthDate: nil, sex: .female, heightCm: 169, weightKg: 61.5,
                   healthGoal: .gainMuscle, dietaryPreferences: [])
    )
    .environment(SessionStore())
}
