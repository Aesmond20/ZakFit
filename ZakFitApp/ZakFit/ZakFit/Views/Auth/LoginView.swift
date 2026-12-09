//
//  LoginView.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct LoginView: View {
    @Environment(SessionStore.self) private var session
    @State private var viewModel = LoginViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                    Image(.logo)
                        .accessibilityLabel("ZakFit")

                    AuthHeader(title: "Connexion", subtitle: "Content de te revoir !")

                    if let message = viewModel.errorMessage {
                        MessageBanner(kind: .error, text: message)
                    }

                    VStack(spacing: AppToken.stackSpacing) {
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
                            placeholder: "Ton mot de passe",
                            text: $viewModel.password,
                            error: viewModel.passwordError,
                            isSecure: true,
                            contentType: .password
                        )
                    }
                }
                .padding(AppToken.screenPadding)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) { bottomBar }
            .screenBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
        }
    }

    private var bottomBar: some View {
        VStack(spacing: AppToken.Primitive.spacing1) {
            Button {
                Task {
                    if let user = await viewModel.login() {
                        session.didAuthenticate(user)
                    }
                }
            } label: {
                if viewModel.isLoading {
                    ProgressView().tint(Color(.ink))
                } else {
                    Text("Se connecter")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(viewModel.isLoading)

            HStack(spacing: AppToken.Primitive.spacing1) {
                Text("Pas encore de compte ?")
                    .font(AppFont.subheadline)
                    .foregroundStyle(Color(.textSecondary))
                NavigationLink {
                    RegisterView()
                } label: {
                    Text("Créer un compte").underline()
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
    LoginView()
        .environment(SessionStore())
}
