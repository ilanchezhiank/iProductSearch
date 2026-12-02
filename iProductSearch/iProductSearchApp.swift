//
//  iProductSearchApp.swift
//  iProductSearch
//
//  Created by Ilanchezhian Kuppusamy on 30/11/26.
//

import SwiftUI

@main
struct iProductSearchApp: App {

    @State private var viewModel = ProductSearchViewModel(
        client: ProductSearchClient()
    )

    var body: some Scene {
        WindowGroup {
            ProductSearchView(viewModel: viewModel)
        }
    }
}
