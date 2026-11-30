//
//  ProductSearchView.swift
//  iProductSearch
//
//  Created by Ilanchezhian Kuppusamy on 30/11/26.
//

import SwiftUI

struct ProductSearchView: View {
    private enum Field: Hashable {
        case product
        case location
        case budget
    }

    @State private var viewModel: ProductSearchViewModel
    @State private var productQuery = ""
    @State private var location = "Bengaluru, India"
    @State private var maxBudgetText = ""
    @State private var activeSafariItem: SafariSheetItem?
    @FocusState private var focusedField: Field?

    init(viewModel: ProductSearchViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchHeaderView
                    .padding()
                    .background(.bar)

                Divider()

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 16) {
                        if let errorMessage = viewModel.errorMessage {
                            statusCard(title: "Error", tint: .red) {
                                Text(errorMessage)
                                    .foregroundStyle(.red)
                            }
                        }

                        if !viewModel.summary.isEmpty {
                            statusCard(title: "Summary", tint: .secondary) {
                                Text(viewModel.summary)
                            }
                        }

                        if !viewModel.results.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Results")
                                    .font(.headline)

                                ForEach(viewModel.results) { item in
                                    productCard(item)
                                }
                            }
                        } else if !viewModel.isLoading
                            && !viewModel.summary.isEmpty
                        {
                            ContentUnavailableView(
                                "No Listings Found",
                                systemImage: "bag.badge.questionmark",
                                description: Text(
                                    "No authentic in-stock listings matched this search. Check the summary above or try a broader query."
                                )
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 24)
                        }

                        if !viewModel.groundingSources.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Sources")
                                    .font(.headline)

                                ForEach(viewModel.groundingSources, id: \.self)
                                { source in
                                    if let url = URL(string: source) {
                                        Link(source, destination: url)
                                            .font(.caption)
                                            .lineLimit(1)
                                            .truncationMode(.middle)
                                    } else {
                                        Text(source)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(
                                .secondary.opacity(0.08),
                                in: RoundedRectangle(cornerRadius: 12)
                            )
                        }
                    }
                    .padding()
                }
                .scrollDismissesKeyboard(.interactively)
                .overlay {
                    if viewModel.isLoading {
                        loadingOverlay
                    }
                }
            }
            .navigationTitle("Product Search")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $activeSafariItem) { item in
                SafariView(url: item.url)
                    .ignoresSafeArea()
            }
        }
    }

    private var searchHeaderView: some View {
        VStack(spacing: 10) {
            ClearableTextField(
                "Product name (e.g., Sony WH-1000XM5)",
                text: $productQuery,
                focusState: $focusedField,
                equals: .product,
                clearAccessibilityLabel: "Clear product query"
            )
            .textInputAutocapitalization(.words)
            .submitLabel(.search)
            .onSubmit {
                triggerSearch()
            }

            HStack(spacing: 10) {
                ClearableTextField(
                    "Location",
                    text: $location,
                    focusState: $focusedField,
                    equals: .location,
                    clearAccessibilityLabel: "Clear location"
                )
                .textInputAutocapitalization(.words)

                ClearableTextField(
                    "Max Budget",
                    text: $maxBudgetText,
                    focusState: $focusedField,
                    equals: .budget,
                    clearAccessibilityLabel: "Clear max budget"
                )
                .keyboardType(.decimalPad)
                .frame(maxWidth: 130)
            }

            Button {
                triggerSearch()
            } label: {
                HStack {
                    Text(
                        viewModel.isLoading ? "Searching..." : "Search Products"
                    )
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(
                viewModel.isLoading
                    || productQuery.trimmingCharacters(in: .whitespaces).isEmpty
            )
        }
    }

    private func productCard(_ item: FilteredProduct) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                Text(item.title)
                    .font(.headline)
                Spacer()
                Text(item.price)
                    .font(.subheadline.bold())
            }

            Text("\(item.retailer) • \(item.availability)")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(item.matchReason)
                .font(.subheadline)

            if let url = item.webURL {
                Button("View Listing") {
                    activeSafariItem = SafariSheetItem(url: url)
                }
                .font(.caption.bold())
                .padding(.top, 2)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(.quaternary, lineWidth: 1)
        )
    }

    private func statusCard<Content: View>(
        title: String,
        tint: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
                .foregroundStyle(tint)
            content()
                .font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            .secondary.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12)
        )
    }

    private func triggerSearch() {
        let trimmedQuery = productQuery.trimmingCharacters(in: .whitespaces)
        guard !viewModel.isLoading, !trimmedQuery.isEmpty else { return }

        let budget = Double(maxBudgetText.trimmingCharacters(in: .whitespaces))
        Task {
            await viewModel.performSearch(
                product: trimmedQuery,
                location: location,
                maxBudget: budget
            )
        }
    }

    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.18)
                .ignoresSafeArea()

            VStack(spacing: 10) {
                ProgressView()
                    .controlSize(.large)
                Text("Searching...")
                    .font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 18)
            .background(
                .regularMaterial,
                in: RoundedRectangle(cornerRadius: 14)
            )
        }
        .allowsHitTesting(true)
    }
}
