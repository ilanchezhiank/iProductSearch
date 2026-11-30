//
//  ProductSearchModels.swift
//  iProductSearch
//
//  Created by Ilanchezhian Kuppusamy on 30/11/26.
//

import Foundation

struct ProductSearchRequest: Encodable, Sendable {
    let product: String
    let location: String
    let maxBudget: Double?
}

struct FilteredProduct: Decodable, Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let price: String
    let retailer: String
    let availability: String
    let matchReason: String
    let sourceURL: String

    var webURL: URL? {
        URL(string: sourceURL)
    }
}

struct ProductSearchResponse: Decodable, Equatable, Sendable {
    let summary: String
    let results: [FilteredProduct]
    let groundingSources: [String]
    let searchSuggestionsHTML: String?
}
