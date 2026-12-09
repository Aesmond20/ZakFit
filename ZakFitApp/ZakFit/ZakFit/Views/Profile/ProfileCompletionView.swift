//
//  ProfileCompletionView.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct ProfileCompletionView: View {
    @Environment(SessionStore.self) private var session
    @State private var viewModel: ProfileFormViewModel

    init(user: User) {
        _viewModel = State(initialValue: ProfileFormViewModel(user: user, mode: .completion))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                AuthHeader(
                    title: "Parle-nous de toi",
                    subtitle: "Ça sert à calculer ton objectif calorique. Tu pourras tout modifier plus tard."
                )

                if let message = viewModel.errorMessage {
                    MessageBanner(kind: .error, text: message)
                }

                TitledSection(title: "Sexe") {
                    SegmentedPicker(options: Sex.allCases, selection: $viewModel.sex) { $0.label }
                    if let error = viewModel.sexError {
                        Text(error)
                            .font(AppFont.footnote)
                            .foregroundStyle(Color(.danger))
                    }
                }

                TitledSection(title: "Date de naissance") {
                    DatePicker("Date de naissance", selection: $viewModel.birthDate,
                               in: ...Date.now, displayedComponents: .date)
                        .labelsHidden()
                        .environment(\.locale, Formatters.locale)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, AppToken.fieldHorizontalPadding)
                        .frame(height: AppToken.fieldHeight)
                        .background(Color(.card), in: .rect(cornerRadius: AppToken.fieldCornerRadius, style: .continuous))
                }

                HStack(alignment: .top, spacing: AppToken.stackSpacing) {
                    FormField(label: "Taille (cm)", placeholder: "169", text: $viewModel.heightText,
                              error: viewModel.heightError, keyboard: .numberPad)
                    FormField(label: "Poids (kg)", placeholder: "62", text: $viewModel.weightText,
                              error: viewModel.weightError, keyboard: .decimalPad)
                }

                TitledSection(title: "Ton objectif") {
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
            }
            .padding(AppToken.screenPadding)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            Button {
                Task {
                    if let user = await viewModel.save() {
                        session.update(user)
                    }
                }
            } label: {
                if viewModel.isSaving {
                    ProgressView().tint(Color(.ink))
                } else {
                    Text("C'est parti")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(viewModel.isSaving)
            .padding(.horizontal, AppToken.screenPadding)
            .padding(.top, AppToken.Primitive.spacing2)
            .background(Color(.surface))
        }
        .screenBackground()
    }
}

#Preview {
    ProfileCompletionView(
        user: User(id: UUID(), firstName: "Camille", lastName: "Durand", email: "camille@email.fr",
                   birthDate: nil, sex: nil, heightCm: nil, weightKg: nil,
                   healthGoal: nil, dietaryPreferences: [])
    )
    .environment(SessionStore())
}
