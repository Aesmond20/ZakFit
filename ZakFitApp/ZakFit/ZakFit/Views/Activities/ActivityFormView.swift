//
//  ActivityFormView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct ActivityFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ActivityFormViewModel
    private let onSaved: (Activity) -> Void

    init(types: [ActivityType], onSaved: @escaping (Activity) -> Void = { _ in }) {
        _viewModel = State(initialValue: ActivityFormViewModel(types: types))
        self.onSaved = onSaved
    }

    init(activity: Activity, types: [ActivityType], onSaved: @escaping (Activity) -> Void = { _ in }) {
        _viewModel = State(initialValue: ActivityFormViewModel(activity: activity, types: types))
        self.onSaved = onSaved
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                SheetHeader(title: viewModel.title)

                if let message = viewModel.errorMessage {
                    MessageBanner(kind: .error, text: message)
                }

                TitledSection(title: "Quelle activité ?") {
                    FlowLayout {
                        ForEach(viewModel.types) { type in
                            Chip(title: type.name, isSelected: viewModel.typeID == type.id) {
                                viewModel.typeID = type.id
                            }
                        }
                    }
                    if let error = viewModel.typeError {
                        Text(error)
                            .font(AppFont.footnote)
                            .foregroundStyle(Color(.danger))
                    }
                }

                FormField(label: "Durée (min)", placeholder: "45", text: $viewModel.durationText,
                          error: viewModel.durationError, keyboard: .numberPad)
                FormField(label: "Calories brûlées (facultatif)", placeholder: "Laisse vide si tu ne sais pas",
                          text: $viewModel.caloriesText, error: viewModel.caloriesError, keyboard: .numberPad)

                TitledSection(title: "Quand ?") {
                    HStack(spacing: AppToken.cardPadding) {
                        IconTile(systemImage: "calendar", size: AppToken.cardIconTileSize)
                        DatePicker("Date et heure de la séance", selection: $viewModel.performedAt, in: ...Date.now,
                                   displayedComponents: [.date, .hourAndMinute])
                            .labelsHidden()
                        Spacer(minLength: 0)
                    }
                    .cardStyle()
                }
            }
            .padding(AppToken.screenPadding)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            BottomActionButton(title: viewModel.saveTitle, isLoading: viewModel.isSaving) {
                if let activity = await viewModel.save() {
                    onSaved(activity)
                    dismiss()
                }
            }
        }
        .screenBackground()
        .presentationDragIndicator(.visible)
        .task { await viewModel.loadTypesIfNeeded() }
    }
}

#Preview {
    ActivityFormView(types: [])
}
