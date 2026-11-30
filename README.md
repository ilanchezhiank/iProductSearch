# Demo

https://github.com/user-attachments/assets/1073eb4f-3107-499c-b768-b6ce98aca06c


# Product Search

An iOS app for searching products by location and optional budget using SwiftUI, an `@Observable` view model, and a Cloudflare Worker proxy connected to Gemini.

## Architecture

- **SwiftUI Frontend (`ProductSearchView`, `ClearableTextField`)**: Fixed search header (`product`, `location`, optional `maxBudget`) with keyboard dismissal, clearable inputs, loading overlay, empty-state handling (`ContentUnavailableView`), and an in-app `SFSafariViewController` sheet for product listings.
- **State & Networking (`ProductSearchViewModel`, `ProductSearchClient`)**: `@MainActor` `@Observable` view model calling the Cloudflare Worker endpoint over `POST` with `X-App-Token` authentication and decoding structured JSON responses (`summary`, `results`, `groundingSources`).
- **Cloudflare Worker Proxy (`product-search-proxy`)**: Verifies `X-App-Token`, forwards requests to Gemini, and returns structured JSON responses.

## Setup

1. Pass `APP_CLIENT_TOKEN` (matching your Worker secret) into `ProductSearchClient(appToken:)` at app launch.
2. Build and run the app in Xcode, enter a product query, location, and optional budget, and tap **Search Products**.

## Usage
```swift
let client = ProductSearchClient(appToken: "<YOUR_APP_CLIENT_TOKEN>")
let viewModel = ProductSearchViewModel(client: client)
ProductSearchView(viewModel: viewModel)
```
