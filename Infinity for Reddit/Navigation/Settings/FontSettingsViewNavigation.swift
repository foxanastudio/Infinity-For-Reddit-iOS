//
//  FontSettingsViewNavigation.swift
//  Infinity for Reddit
//
//  Created by Joeylr on 2025-11-14.
//

enum FontSettingsViewNavigation: Hashable {
    case fontPreview
    
    var navigationBarTitle: String {
        switch self {
        case .fontPreview:
            return "Font Preview"
        }
    }
}
