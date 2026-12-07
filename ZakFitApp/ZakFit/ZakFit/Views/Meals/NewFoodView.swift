//
//  NewFoodView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct NewFoodView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: NewFoodViewModel
    private let onCreated: (Food) -> Void

    init(name: String = "", onCreated: @escaping (Food) -> Void) {
        _viewModel = State(initialValue: NewFoodViewModel(name: name))
        self.onCreated = onCreated
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                SheetHeader(title: "Nouvel aliment")

                if let message = viewModel.errorMessage {
                    MessageBanner(kind: .error, text: message)
                }

                FormField(label: "Nom de l'aliment", placeholder: "Gâteau de mamie", text: $viewModel.name,
                          error: viewModel.nameError)

                TitledSection(title: "Valeurs pour 100 g") {
                    FormField(label: "Énergie (kcal)", placeholder: "412", text: $viewModel.kcalText,
                              error: viewModel.kcalError, keyboard: .decimalPad)
                    HStack(alignment: .top, spacing: AppToken.stackSpacing) {
                        FormField(label: "Protéines (g)", placeholder: "6", text: $viewModel.proteinText,
                                  error: viewModel.proteinError, keyboard: .decimalPad)
                        FormField(label: "Glucides (g)", placeholder: "52", text: $viewModel.carbsText,
                                  error: viewModel.carbsError, keyboard: .decimalPad)
                        FormField(label: "Lipides (g)", placeholder: "19", text: $viewModel.fatText,
                                  error: viewModel.fatError, keyboard: .decimalPad)
                    }
                }

                FormField(label: "Poids d'une portion (g), facultatif", placeholder: "80",
                          text: $viewModel.portionText, error: viewModel.portionError,
                          hint: "Avec le poids d'une portion, tu pourras saisir la quantité en unités (ex. 2 parts).",
                          keyboard: .decimalPad)
            }
            .padding(AppToken.screenPadding)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            BottomActionButton(title: "Créer l'aliment", isLoading: viewModel.isSaving) {
                if let food = await viewModel.save() {
                    onCreated(food)
                    dismiss()
                }
            }
        }
        .screenBackground()
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    NewFoodView(name: "Gâteau de mamie") { _ in }
}
