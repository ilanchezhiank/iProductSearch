//
//  ProductSearchClient.swift
//  iProductSearch
//
//  Created by Ilanchezhian Kuppusamy on 30/11/26.
//

import Foundation

enum ProductSearchError: LocalizedError {
    case invalidEndpoint
    case invalidToken
    case unauthorized
    case httpError(statusCode: Int, message: String)
    case decodingFailed(Error)

    var errorDescription: String? {
        switch self {
        case .invalidEndpoint:
            return "The proxy endpoint URL is invalid."
        case .invalidToken:
            return "Missing or empty X-App-Token."
        case .unauthorized:
            return
                "Unauthorized request (401). Check that your X-App-Token matches the Worker secret."
        case .httpError(let statusCode, let message):
            return "Request failed with status \(statusCode): \(message)"
        case .decodingFailed(let error):
            return
                "Failed to decode proxy response: \(error.localizedDescription)"
        }
    }
}

struct ProductSearchClient: Sendable {
    static let endpointURL = URL(
        string: "https://product-search-proxy.productsearch.workers.dev"
    )!

    private let session: URLSession

    init(
        session: URLSession = .shared
    ) {
        self.session = session
    }

    func search(
        product: String,
        location: String,
        maxBudget: Double? = nil
    ) async throws -> ProductSearchResponse {

        var request = URLRequest(url: Self.endpointURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = AppConfig.appClientToken {
            request.setValue(token, forHTTPHeaderField: "X-App-Token")
        }
        request.timeoutInterval = 30

        let payload = ProductSearchRequest(
            product: product,
            location: location,
            maxBudget: maxBudget
        )
        request.httpBody = try JSONEncoder().encode(payload)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ProductSearchError.httpError(
                statusCode: -1,
                message: "Invalid HTTP response."
            )
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 401 {
                throw ProductSearchError.unauthorized
            }
            let message =
                String(data: data, encoding: .utf8) ?? "Unknown server error"
            throw ProductSearchError.httpError(
                statusCode: httpResponse.statusCode,
                message: message
            )
        }

        do {
            return try JSONDecoder().decode(
                ProductSearchResponse.self,
                from: data
            )
        } catch {
            throw ProductSearchError.decodingFailed(error)
        }
    }
}
