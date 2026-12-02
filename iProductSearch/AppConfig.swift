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
            let token = Bundle.main.object(forInfoDictionaryKey: "AppClientToken") as? String,
            !token.isEmpty,
            !token.hasPrefix("$(")
        else {
            return nil
        }
        return token
    }
}
