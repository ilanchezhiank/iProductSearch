//
//  AppConfig.swift
//  iProductSearch
//
//  Created by Ilanchezhian Kuppusamy on 02/12/26.
//

import Foundation

enum AppConfig {
    static var appClientToken: String? {
        guard
            let token = Bundle.main.object(
                forInfoDictionaryKey: "AppClientToken"
            ) as? String
        else {
            return nil
        }

        let trimmedToken = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedToken.isEmpty, !trimmedToken.hasPrefix("$(") else {
            return nil
        }

        return trimmedToken
    }
}
