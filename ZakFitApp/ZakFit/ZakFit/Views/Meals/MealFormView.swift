//
//  MealFormView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

enum MealFormRoute: Hashable {
    case search
    case quantity(MealItem)
}

struct MealFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: MealFormViewModel
    @State private var path: [MealFormRoute] = []
    private let onSaved: (Meal) -> Void

    init(type: MealType, eatenAt: Date, onSaved: @escaping (Meal) -> Void = { _ in }) {
        _viewModel = State(initialValue: MealFormViewModel(type: type, eatenAt: eatenAt))
        self.onSaved = onSaved
    }

    init(meal: Meal, onSaved: @escaping (Meal) -> Void = { _ in }) {
        _viewModel = State(initialValue: MealFormViewModel(meal: meal))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                    SheetHeader(title: viewModel.title)

                    if let message = viewModel.errorMessage {
                        MessageBanner(kind: .error, text: message)
                    }

                    field("Quel repas ?") {
                        SegmentedPicker(options: MealType.allCases, selection: $viewModel.type) { $0.shortLabel }
                    }

                    field("Quand ?") {
                        HStack(spacing: AppToken.cardPadding) {
                            IconTile(systemImage: "calendar", size: AppToken.cardIconTileSize)
                            DatePicker("Date et heure du repas", selection: $viewModel.eatenAt, in: ...Date.now,
                                       displayedComponents: [.date, .hourAndMinute])
                                .labelsHidden()
                            Spacer(minLength: 0)
                        }
                        .cardStyle()
                    }

                    field("Aliments", trailing: "\(viewModel.items.count)") {
                        foods
                    }
                }
                .padding(AppToken.screenPadding)
            }
            .screenBackground()
            .safeAreaInset(edge: .bottom) { bottomBar }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: MealFormRoute.self) { route in
                destination(route)
            }
        }
        .presentationDragIndicator(.visible)
    }

    private var foods: some View {
        VStack(spacing: AppToken.stackSpacing) {
            ForEach(viewModel.items) { item in
                NavigationLink(value: MealFormRoute.quantity(item)) {
                    ListRow(title: item.name, subtitle: item.quantityText,
                            value: Formatters.kcal(item.nutrition.kcal), style: .card)
                        .cardStyle()
                }
                .buttonStyle(.plain)
            }

            NavigationLink(value: MealFormRoute.search) {
                HStack(spacing: AppToken.Primitive.spacing2) {
                    ListRow(title: "Ajouter un aliment", subtitle: "Rechercher dans la base",
                            showsChevron: false, style: .card)
                    Image(systemName: "plus")
                        .font(AppFont.headline)
                        .foregroundStyle(Color(.ink))
                        .frame(width: AppToken.roundButtonSize, height: AppToken.roundButtonSize)
                        .background(Color(.brand), in: .circle)
                        .accessibilityHidden(true)
                }
                .cardStyle()
            }
            .buttonStyle(.plain)
        }
    }

    private var bottomBar: some View {
        VStack(spacing: AppToken.stackSpacing) {
            HStack(alignment: .firstTextBaseline, spacing: AppToken.Primitive.spacing1) {
                Text("Total du repas")
                    .font(AppFont.body)
                    .foregroundStyle(Color(.textSecondary))
                Spacer()
                Text(Formatters.number(viewModel.totalKcal))
                    .font(AppFont.number)
                    .foregroundStyle(Color(.ink))
                Text("kcal")
                    .font(AppFont.subheadline)
                    .foregroundStyle(Color(.textSecondary))
            }
            .padding(.horizontal, AppToken.screenPadding)

            BottomActionButton(title: viewModel.saveTitle, isLoading: viewModel.isSaving) {
                if let meal = await viewModel.save() {
                    onSaved(meal)
                    dismiss()
                }
            }
            .disabled(viewModel.items.isEmpty)
        }
        .padding(.top, AppToken.stackSpacing)
        .background(Color(.surface))
    }

    @ViewBuilder
    private func destination(_ route: MealFormRoute) -> some View {
        switch route {
        case .search:
            FoodSearchView { food in
                path.append(.quantity(viewModel.item(for: food)))
            }
        case .quantity(let item):
            QuantityView(item: item, isInMeal: viewModel.contains(item)) { updated in
                viewModel.upsert(updated)
                path.removeAll()
            } onRemove: {
                viewModel.remove(item)
                path.removeAll()
            }
        }
    }

    private func field<Content: View>(_ title: String, trailing: String? = nil,
                                      @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AppToken.fieldLabelSpacing) {
            HStack {
                Text(title)
                Spacer()
                if let trailing {
                    Text(trailing).foregroundStyle(Color(.textSecondary))
                }
            }
            .font(AppFont.subheadline)
            .foregroundStyle(Color(.ink))
            content()
        }
    }
}

#Preview {
    MealFormView(type: .dinner, eatenAt: .now)
}
