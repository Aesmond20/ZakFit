//
//  ActivitiesFiltersView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct ActivityFiltersView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ActivityFiltersViewModel
    private let onApply: (ActivityFilters) -> Void

    init(filters: ActivityFilters, types: [ActivityType], onApply: @escaping (ActivityFilters) -> Void) {
        _viewModel = State(initialValue: ActivityFiltersViewModel(filters: filters, types: types))
        self.onApply = onApply
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                SheetHeader(title: "Filtrer et trier")

                TitledSection(title: "Type d'activité") {
                    FlowLayout {
                        Chip(title: "Toutes", isSelected: viewModel.filters.typeID == nil) {
                            viewModel.filters.typeID = nil
                        }
                        ForEach(viewModel.types) { type in
                            Chip(title: type.name, isSelected: viewModel.filters.typeID == type.id) {
                                viewModel.filters.typeID = type.id
                            }
                        }
                    }
                }

                TitledSection(title: "Durée minimale", trailing: viewModel.minDurationText) {
                    Slider(value: durationBinding, in: 0...Double(ActivityFilters.maxMinDuration),
                           step: Double(ActivityFilters.minDurationStep))
                        .tint(Color(.ink))
                        .accessibilityLabel("Durée minimale")
                        .accessibilityValue(viewModel.minDurationText)
                }

                TitledSection(title: "Période") {
                    SegmentedPicker(options: ActivityPeriod.allCases, selection: $viewModel.filters.period) { $0.label }
                    if viewModel.filters.period == .custom {
                        HStack(alignment: .top, spacing: AppToken.stackSpacing) {
                            VStack(alignment: .leading, spacing: AppToken.fieldLabelSpacing) {
                                fieldLabel("Du")
                                DatePicker("Du", selection: $viewModel.filters.from,
                                           in: ...viewModel.filters.to, displayedComponents: .date)
                                    .labelsHidden()
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            VStack(alignment: .leading, spacing: AppToken.fieldLabelSpacing) {
                                fieldLabel("Au")
                                DatePicker("Au", selection: $viewModel.filters.to,
                                           in: viewModel.filters.from...Date.now, displayedComponents: .date)
                                    .labelsHidden()
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }

                TitledSection(title: "Trier par") {
                    SegmentedPicker(options: ActivitySort.allCases, selection: sortBinding) { $0.label }
                    SegmentedPicker(options: viewModel.orderOptions, selection: orderBinding) {
                        $0.label(for: viewModel.filters.sort)
                    }
                }
            }
            .padding(AppToken.screenPadding)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                BottomActionButton(title: viewModel.applyTitle) {
                    onApply(viewModel.filters)
                    dismiss()
                }
                Button("Tout réinitialiser") {
                    viewModel.reset()
                }
                .buttonStyle(LinkButtonStyle())
                .frame(maxWidth: .infinity)
                .background(Color(.surface))
            }
        }
        .task(id: viewModel.filters) { await viewModel.countResults() }
        .screenBackground()
        .presentationDragIndicator(.visible)
        .animation(.snappy, value: viewModel.filters.period)
    }

    private var durationBinding: Binding<Double> {
        Binding {
            Double(viewModel.filters.minDuration)
        } set: { value in
            viewModel.filters.minDuration = Int(value)
        }
    }

    private var sortBinding: Binding<ActivitySort?> {
        Binding {
            viewModel.filters.sort
        } set: { sort in
            if let sort { viewModel.selectSort(sort) }
        }
    }

    private var orderBinding: Binding<SortDirection?> {
        Binding {
            viewModel.filters.order
        } set: { order in
            if let order { viewModel.filters.order = order }
        }
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(AppFont.subheadline)
            .foregroundStyle(Color(.ink))
    }
}

#Preview {
    ActivityFiltersView(filters: ActivityFilters(), types: []) { _ in }
}
