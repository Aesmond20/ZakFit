//
//  RegisterView.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct RegisterView: View {
    @Environment(SessionStore.self) private var session
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = RegisterViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                AuthHeader(title: "Crée ton compte", subtitle: "Quelques infos et c'est parti.")

                if let message = viewModel.errorMessage {
                    MessageBanner(kind: .error, text: message)
                }

                VStack(spacing: AppToken.stackSpacing) {
                    HStack(alignment: .top, spacing: AppToken.stackSpacing) {
                        FormField(
                            label: "Prénom",
                            placeholder: "Ambre",
                            text: $viewModel.firstName,
                            error: viewModel.firstNameError,
                            contentType: .givenName
                        )
                        FormField(
                            label: "Nom",
                            placeholder: "Brisson",
                            text: $viewModel.lastName,
                            error: viewModel.lastNameError,
                            contentType: .familyName
                        )
                    }
                    FormField(
                        label: "Email",
                        placeholder: "prenom@email.fr",
                        text: $viewModel.email,
                        error: viewModel.emailError,
                        contentType: .username,
                        keyboard: .emailAddress
                    )
                    FormField(
                        label: "Mot de passe",
                        placeholder: "8 caractères minimum",
                        text: $viewModel.password,
                        error: viewModel.passwordError,
                        hint: "8 caractères minimum.",
                        isSecure: true,
                        contentType: .newPassword
                    )
                    FormField(
                        label: "Confirmation du mot de passe",
                        placeholder: "Le même mot de passe",
                        text: $viewModel.confirmPassword,
                        error: viewModel.confirmPasswordError,
                        isSecure: true,
                        contentType: .newPassword
                    )
                }
            }
            .padding(AppToken.screenPadding)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) { bottomBar }
        .screenBackground()
        .navigationBarTitleDisplayMode(.inline)
    }

    private var bottomBar: some View {
        VStack(spacing: AppToken.Primitive.spacing1) {
            Button {
                Task {
                    if let user = await viewModel.register() {
                        session.didAuthenticate(user)
                    }
                }
            } label: {
                if viewModel.isLoading {
                    ProgressView().tint(Color(.ink))
                } else {
                    Text("Créer mon compte")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(viewModel.isLoading)

            HStack(spacing: AppToken.Primitive.spacing1) {
                Text("Déjà un compte ?")
                    .font(AppFont.subheadline)
                    .foregroundStyle(Color(.textSecondary))
                Button {
                    dismiss()
                } label: {
                    Text("Se connecter").underline()
                }
                .buttonStyle(LinkButtonStyle())
            }
        }
        .padding(.horizontal, AppToken.screenPadding)
        .padding(.top, AppToken.Primitive.spacing2)
        .background(Color(.surface))
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
    .environment(SessionStore())
}
