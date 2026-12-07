//
//  FoodSearchView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct FoodSearchView: View {
    let onSelect: (Food) -> Void

    @State private var viewModel = FoodSearchViewModel()
    @State private var isCreatingFood = false
    @State private var createdFood: Food?
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                searchField

                if let message = viewModel.errorMessage {
                    MessageBanner(kind: .error, text: message)
                }

                TitledSection(title: "Résultats", trailing: "\(viewModel.results.count)") {
                    if viewModel.results.isEmpty {
                        if !viewModel.isLoading {
                            Text("Aucun aliment ne correspond à ta recherche.")
                                .font(AppFont.subheadline)
                                .foregroundStyle(Color(.textSecondary))
                        }
                    } else {
                        VStack(spacing: 0) {
                            ForEach(viewModel.results) { food in
                                Button {
                                    onSelect(food)
                                } label: {
                                    ListRow(title: food.name, subtitle: viewModel.subtitle(for: food),
                                            value: Formatters.kcal(food.kcalPer100g))
                                }
                                if food.id != viewModel.results.last?.id {
                                    Divider().overlay(Color(.divider))
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .cardStyle()
                    }
                }

                VStack(alignment: .leading, spacing: AppToken.stackSpacing) {
                    Text("Tu ne trouves pas ton aliment ?")
                        .font(AppFont.subheadline)
                        .foregroundStyle(Color(.textSecondary))
                    Button("Créer un aliment personnalisé") {
                        isCreatingFood = true
                    }
                    .buttonStyle(.secondary)
                }
            }
            .padding(AppToken.screenPadding)
        }
        .scrollDismissesKeyboard(.interactively)
        .screenBackground()
        .navigationTitle("Ajouter un aliment")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .task(id: viewModel.query) { await viewModel.search() }
        .onAppear { isSearchFocused = true }
        .sheet(isPresented: $isCreatingFood, onDismiss: {
            if let createdFood {
                self.createdFood = nil
                onSelect(createdFood)
            }
        }) {
            NewFoodView(name: viewModel.query) { food in
                createdFood = food
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: AppToken.stackSpacing) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color(.textSecondary))
                .accessibilityHidden(true)
            TextField("", text: $viewModel.query,
                      prompt: Text("Rechercher un aliment").foregroundStyle(Color(.textTertiary)))
                .font(AppFont.body)
                .foregroundStyle(Color(.ink))
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($isSearchFocused)
            if !viewModel.query.isEmpty {
                Button {
                    viewModel.query = ""
                } label: {
                    Image(systemName: "xmark")
                        .font(AppFont.footnote.weight(.semibold))
                        .foregroundStyle(Color(.textSecondary))
                        .frame(width: AppToken.minimumTapSize, height: AppToken.minimumTapSize)
                }
                .accessibilityLabel("Effacer la recherche")
            }
        }
        .padding(.horizontal, AppToken.fieldHorizontalPadding)
        .frame(height: AppToken.fieldHeight)
        .background(Color(.card), in: .rect(cornerRadius: AppToken.fieldCornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AppToken.fieldCornerRadius, style: .continuous)
                .strokeBorder(isSearchFocused ? Color(.ink) : .clear, lineWidth: AppToken.borderWidth)
        }
    }
}

#Preview {
    NavigationStack {
        FoodSearchView { _ in }
    }
}
