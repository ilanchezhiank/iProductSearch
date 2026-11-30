# Demo

https://github.com/user-attachments/assets/1073eb4f-3107-499c-b768-b6ce98aca06c



# ProductSearchClient Swift Files

## Included Files
- `ProductSearchModels.swift`: `Codable` and `Sendable` request/response structs (`ProductSearchRequest`, `FilteredProduct`, `ProductSearchResponse`).
- `ProductSearchClient.swift`: Async `URLSession` client configured for `https://product-search-proxy.productsearch.workers.dev` with `X-App-Token` authentication and typed `ProductSearchError` handling.
- `ProductSearchViewModel.swift`: `@Observable` `@MainActor` view model managing loading, error, summary, results, and grounding sources state.
- `ProductSearchView.swift`: SwiftUI view connected to `ProductSearchViewModel` displaying search inputs, summary, product listings, and external links.

## Usage
```swift
let client = ProductSearchClient(appToken: "<YOUR_APP_CLIENT_TOKEN>")
let viewModel = ProductSearchViewModel(client: client)
ProductSearchView(viewModel: viewModel)
```
