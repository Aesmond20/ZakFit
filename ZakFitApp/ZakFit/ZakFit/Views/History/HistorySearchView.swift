//
//  HistorySearchView.swift
//  ZakFit
//
//  Created by Aesmond on 08/12/2026.
//

import SwiftUI

struct HistorySearchView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: HistorySearchViewModel
    let onSearch: (Date, Date) -> Void

    init(period: HistoryViewModel.Period, onSearch: @escaping (Date, Date) -> Void) {
        _viewModel = State(initialValue: HistorySearchViewModel(from: period.from, to: min(period.to, .now)))
        self.onSearch = onSearch
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                SheetHeader(title: "Chercher une date")

                Text("Choisis un jour ou une période : tu verras le bilan et le détail jour par jour.")
                    .font(AppFont.subheadline)
                    .foregroundStyle(Color(.textSecondary))

                TitledSection(title: "Période", trailing: viewModel.dayCountText) {
                    VStack(spacing: 0) {
                        dateRow("Du", selection: $viewModel.from)
                        Divider().overlay(Color(.divider))
                        dateRow("Au", selection: $viewModel.to)
                    }
                    .listCardStyle()

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(AppFont.footnote)
                            .foregroundStyle(Color(.danger))
                    }
                }
            }
            .padding(AppToken.screenPadding)
        }
        .safeAreaInset(edge: .bottom) {
            BottomActionButton(title: "Afficher", systemImage: "magnifyingglass") {
                onSearch(viewModel.from, viewModel.to)
                dismiss()
            }
            .disabled(!viewModel.isValid)
        }
        .screenBackground()
        .environment(\.locale, Formatters.locale)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func dateRow(_ label: String, selection: Binding<Date>) -> some View {
        HStack {
            Text(label)
                .font(AppFont.body)
                .foregroundStyle(Color(.ink))
            Spacer()
            DatePicker(label, selection: selection, in: ...Date.now, displayedComponents: .date)
                .labelsHidden()
        }
        .padding(.vertical, AppToken.Primitive.spacing2)
        .frame(minHeight: AppToken.minimumTapSize)
    }
}

#Preview {
    HistorySearchView(period: HistoryViewModel.Period(from: .now, to: .now)) { _, _ in }
}
