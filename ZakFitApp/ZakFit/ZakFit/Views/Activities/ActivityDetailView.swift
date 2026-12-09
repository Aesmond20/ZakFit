//
//  ActivityDetailView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct ActivityDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ActivityDetailViewModel
    @State private var isEditing = false
    @State private var isConfirmingDelete = false
    private let types: [ActivityType]

    init(activity: Activity, types: [ActivityType]) {
        _viewModel = State(initialValue: ActivityDetailViewModel(activity: activity))
        self.types = types
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                if let message = viewModel.errorMessage {
                    MessageBanner(kind: .error, text: message)
                }

                Text(viewModel.dateText)
                    .font(AppFont.subheadline)
                    .foregroundStyle(Color(.textSecondary))

                HStack(alignment: .top) {
                    keyFigure(value: Formatters.number(viewModel.activity.durationMin), unit: "min", caption: "durée")
                    keyFigure(value: viewModel.caloriesValue, unit: "kcal", caption: "brûlées")
                }
                .cardStyle()

                TitledSection(title: "Détails") {
                    VStack(spacing: 0) {
                        ForEach(viewModel.rows) { row in
                            ListRow(title: row.id, value: row.value, showsChevron: false)
                            if row.id != viewModel.rows.last?.id {
                                Divider().overlay(Color(.divider))
                            }
                        }
                    }
                    .listCardStyle()
                }
            }
            .padding(AppToken.screenPadding)
        }
        .safeAreaInset(edge: .bottom) {
            Button("Supprimer l'activité") {
                isConfirmingDelete = true
            }
            .buttonStyle(SecondaryButtonStyle(isDestructive: true))
            .disabled(viewModel.isDeleting)
            .padding(.horizontal, AppToken.screenPadding)
            .padding(.top, AppToken.Primitive.spacing2)
            .background(Color(.surface))
        }
        .screenBackground()
        .navigationTitle(viewModel.activity.type.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Modifier") { isEditing = true }
            }
        }
        .sheet(isPresented: $isEditing) {
            ActivityFormView(activity: viewModel.activity, types: types) { updated in
                viewModel.update(updated)
            }
        }
        .alert("Supprimer cette séance ?", isPresented: $isConfirmingDelete) {
            Button("Supprimer", role: .destructive) {
                Task {
                    if await viewModel.delete() {
                        dismiss()
                    }
                }
            }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text(viewModel.deleteMessage)
        }
    }

    private func keyFigure(value: String, unit: String, caption: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            DisplayValue(value: value, unit: unit)
            Text(caption)
                .font(AppFont.subheadline)
                .foregroundStyle(Color(.textSecondary))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
