//
//  ProductSearchViewModel.swift
//  iProductSearch
//
//  Created by Ilanchezhian Kuppusamy on 30/11/26.
//

import Foundation
import Observation

@Observable
@MainActor
final class ProductSearchViewModel {
    var summary = ""
    var results: [FilteredProduct] = []
    var groundingSources: [String] = []
    var isLoading = false
    var errorMessage: String?

    private let client: ProductSearchClient

    init(client: ProductSearchClient) {
        self.client = client
    }

    func performSearch(product: String, location: String, maxBudget: Double? = nil) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response = try await client.search(
                product: product,
                location: location,
                maxBudget: maxBudget
            )
            summary = response.summary
            results = response.results
            groundingSources = response.groundingSources
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
